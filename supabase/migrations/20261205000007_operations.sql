-- Manager and admin operations, payouts and account deletion.
-- Functions granted to signed-in users check the caller themselves.

create function require_admin() returns void
language plpgsql stable security definer set search_path = '' as
$$ begin if not public.is_admin() then raise exception 'ADMIN_ONLY'; end if; end $$;

create function require_manager(p_gym uuid) returns void
language plpgsql stable security definer set search_path = '' as $$
begin
  if not (public.is_admin() or p_gym in (select public.manager_gym_ids())) then
    raise exception 'NOT_ALLOWED';
  end if;
end $$;

create function audit_note(p_action text, p_entity text, p_id text, p_after jsonb) returns void
language sql security definer set search_path = '' as
$$ insert into public.audit_log (actor_id, action, entity, entity_id, after)
   values (auth.uid(), p_action, p_entity, p_id, p_after) $$;

-- Drafts one statement per gym for a finished Dubai month. Approved and paid ones never change.
create function run_payouts(p_period date) returns int
language plpgsql security definer set search_path = '' as $$
declare v_month date := date_trunc('month', p_period)::date; v_count int;
begin
  -- No signed-in user means the scheduled job, which only the service role can reach.
  if auth.uid() is not null then perform public.require_admin(); end if;
  if v_month + interval '1 month' > date_trunc('month', now() at time zone 'Asia/Dubai') then
    raise exception 'PERIOD_OPEN';
  end if;
  insert into public.payouts as p (gym_id, period, visit_count, total_fils)
  select gym_id, v_month, count(*), sum(payout_fils) from public.checkins
  where status = 'accepted' and dubai_day >= v_month and dubai_day < v_month + interval '1 month'
  group by gym_id
  on conflict (gym_id, period) do update
    set visit_count = excluded.visit_count, total_fils = excluded.total_fils
    where p.status = 'draft';
  get diagnostics v_count = row_count;
  perform public.audit_note('RUN_PAYOUTS', 'payouts', v_month::text, jsonb_build_object('statements', v_count));
  return v_count;
end $$;

create function set_payout_status(p_payout uuid, p_status text) returns void
language plpgsql security definer set search_path = '' as $$
declare v public.payouts;
begin
  perform public.require_admin();
  select * into v from public.payouts where id = p_payout for update;
  if v.id is null or not ((v.status = 'draft' and p_status = 'approved')
                          or (v.status = 'approved' and p_status = 'paid')) then
    raise exception 'BAD_STATUS';
  end if;
  update public.payouts set status = p_status where id = v.id;
  perform public.audit_note('PAYOUT_' || upper(p_status), 'payouts', v.id::text,
    jsonb_build_object('total_fils', v.total_fils));
end $$;

create function payout_statement(p_payout uuid)
returns table (visit_day date, at timestamptz, visit_cost int, payout_fils bigint)
language plpgsql stable security definer set search_path = '' as $$
#variable_conflict use_column
declare v public.payouts;
begin
  select * into v from public.payouts where id = p_payout;
  perform public.require_manager(v.gym_id);
  -- An approved statement is frozen, so later arrivals are left out by their creation time.
  return query
    select c.dubai_day, c.accepted_at, c.visit_cost, c.payout_fils from public.checkins c
    where c.gym_id = v.gym_id and c.status = 'accepted'
      and c.dubai_day >= v.period and c.dubai_day < v.period + interval '1 month'
    order by c.accepted_at
    limit v.visit_count;
end $$;

create function gym_summary(p_gym uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare v_today date := (now() at time zone 'Asia/Dubai')::date;
begin
  perform public.require_manager(p_gym);
  return (select jsonb_build_object(
      'today', count(*) filter (where dubai_day = v_today),
      'month', count(*),
      'month_fils', coalesce(sum(payout_fils), 0))
    from public.checkins
    where gym_id = p_gym and status = 'accepted' and dubai_day >= date_trunc('month', v_today)::date);
end $$;

-- No member names: reception sees them only while checking someone in.
create function gym_visits(p_gym uuid, p_from date, p_to date)
returns table (at timestamptz, status public.checkin_status, reason text, visit_cost int, payout_fils bigint)
language plpgsql stable security definer set search_path = '' as $$
#variable_conflict use_column
begin
  perform public.require_manager(p_gym);
  return query
    select coalesce(c.accepted_at, c.created_at), c.status, c.reason, c.visit_cost, c.payout_fils
    from public.checkins c
    where c.gym_id = p_gym
      and coalesce(c.dubai_day, (c.created_at at time zone 'Asia/Dubai')::date) between p_from and p_to
    order by 1 desc limit 500;
end $$;

create function gym_staff_list(p_gym uuid)
returns table (id uuid, user_id uuid, full_name text, phone text, role text, active boolean)
language plpgsql stable security definer set search_path = '' as $$
#variable_conflict use_column
begin
  perform public.require_manager(p_gym);
  return query
    select s.id, s.user_id, p.full_name, p.phone, s.role, s.active
    from public.gym_staff s join public.profiles p on p.user_id = s.user_id
    where s.gym_id = p_gym order by s.role, p.full_name;
end $$;

create function add_gym_staff(p_gym uuid, p_phone text) returns void
language plpgsql security definer set search_path = '' as $$
declare v_user uuid;
begin
  perform public.require_manager(p_gym);
  if not public.rate_limit_hit('add_staff:' || auth.uid(), 20, 3600) then raise exception 'RATE_LIMITED'; end if;
  select user_id into v_user from public.profiles
  where regexp_replace(phone, '\D', '', 'g') = regexp_replace(p_phone, '\D', '', 'g') and deleted_at is null;
  if v_user is null then raise exception 'MEMBER_NOT_FOUND'; end if;
  insert into public.gym_staff (gym_id, user_id, role) values (p_gym, v_user, 'staff')
  on conflict (gym_id, user_id) do update set active = true;
end $$;

create function admin_members(p_query text)
returns table (user_id uuid, full_name text, phone text, role public.user_role, plan text,
               status public.subscription_status, visits_left int)
language plpgsql stable security definer set search_path = '' as $$
#variable_conflict use_column
begin
  perform public.require_admin();
  return query
    select p.user_id, p.full_name, p.phone, p.role, pl.name_en, s.status, s.visits_left
    from public.profiles p
    left join public.subscriptions s on s.user_id = p.user_id and s.status in ('active','frozen')
    left join public.plans pl on pl.id = s.plan_id
    where p.deleted_at is null and (coalesce(btrim(p_query), '') = ''
       or strpos(lower(coalesce(p.full_name, '')), lower(btrim(p_query))) > 0
       or strpos(coalesce(p.phone, ''), btrim(p_query)) > 0)
    order by p.created_at desc limit 200;
end $$;

create function admin_payments()
returns table (id uuid, full_name text, amount_fils bigint, refunded_fils bigint, status text, created_at timestamptz)
language plpgsql stable security definer set search_path = '' as $$
#variable_conflict use_column
begin
  perform public.require_admin();
  return query
    select m.id, p.full_name, m.amount_fils, m.refunded_fils, m.status, m.created_at
    from public.payments m join public.profiles p on p.user_id = m.user_id
    order by m.created_at desc limit 200;
end $$;

create function admin_reset_device(p_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform public.require_admin();
  update public.devices set active = false, revoked_at = now() where user_id = p_user and active;
  perform public.audit_note('RESET_DEVICE', 'devices', p_user::text, null);
end $$;

-- Personal data is erased at once. Payments, invoices and visits are kept as business records.
create function delete_account(p_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare v public.profiles; v_sub uuid;
begin
  select * into v from public.profiles where user_id = p_user for update;
  if v.user_id is null or v.deleted_at is not null then return; end if;
  if v.role = 'platform_admin' and not exists (select 1 from public.profiles
       where role = 'platform_admin' and deleted_at is null and user_id <> p_user) then
    raise exception 'LAST_ADMIN';
  end if;

  for v_sub in select id from public.subscriptions where user_id = p_user and status in ('active','frozen') loop
    perform public.end_subscription(v_sub, 'cancelled');
  end loop;
  update public.subscriptions set gateway_token_ref = null, cancel_at_period_end = true where user_id = p_user;
  update public.gym_staff set active = false where user_id = p_user;
  update public.devices set active = false, push_token = null, revoked_at = now() where user_id = p_user;
  delete from public.checkin_tokens where user_id = p_user;
  delete from public.favourites where user_id = p_user;
  delete from public.trips where user_id = p_user;
  delete from public.notifications where user_id = p_user;
  update public.reviews set body = null where user_id = p_user;
  update public.tickets set body = '[deleted]' where user_id = p_user;
  update public.profiles set full_name = null, phone = null, dob = null, gender = null, photo_path = null,
    emergency_name = null, emergency_phone = null, deleted_at = now() where user_id = p_user;
  insert into public.deletion_requests (user_id, due_at, completed_at)
  values (p_user, now() + interval '30 days', now());
end $$;

do $$ declare f regprocedure; begin
  for f in select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace
      and p.proname in ('require_admin','require_manager','audit_note','delete_account') loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
  for f in select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace
      and p.proname in ('run_payouts','set_payout_status','payout_statement','gym_summary','gym_visits',
        'gym_staff_list','add_gym_staff','admin_members','admin_payments','admin_reset_device') loop
    execute format('revoke execute on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated, service_role', f);
  end loop;
end $$;
