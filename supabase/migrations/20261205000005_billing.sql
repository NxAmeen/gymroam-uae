alter table payments
  add column plan_id uuid not null references plans,
  add column purpose text not null default 'new' check (purpose in ('new','upgrade','renewal'));

-- Invoices are a snapshot: later profile or company changes do not alter them.
alter table invoices
  add column seller jsonb not null,
  add column buyer_name text not null,
  add column description text not null;

insert into app_config (key, value) values
  ('invoice_seller', '{"name":"DRAFT - legal entity not set","trn":null,"address":null}');

create function new_payment(p_sub uuid, p_user uuid, p_plan public.plans, p_provider text, p_purpose text)
returns public.payments language plpgsql security definer set search_path = '' as $$
declare v_id uuid := gen_random_uuid(); v public.payments;
begin
  insert into public.payments (id, subscription_id, user_id, plan_id, purpose, provider, gateway_ref,
                               amount_fils, vat_fils, status)
  values (v_id, p_sub, p_user, p_plan.id, p_purpose, p_provider, p_provider || '_' || replace(v_id::text, '-', ''),
          p_plan.price_fils,
          -- VAT is inside the price.
          round(p_plan.price_fils::numeric * p_plan.vat_rate_bp / (10000 + p_plan.vat_rate_bp)),
          'pending')
  returning * into v;
  return v;
end $$;

create function create_checkout_payment(p_user uuid, p_plan_code text, p_provider text)
returns public.payments language plpgsql security definer set search_path = '' as $$
declare v_plan public.plans; v_current record; v_sub uuid; v_profile public.profiles;
begin
  select * into v_plan from public.plans where code = p_plan_code and active and price_fils is not null;
  if not found then raise exception 'PLAN_UNAVAILABLE'; end if;

  select * into v_profile from public.profiles where user_id = p_user and deleted_at is null;
  if v_profile.phone is null then raise exception 'PHONE_REQUIRED'; end if;
  if v_profile.full_name is null or v_profile.dob is null or v_profile.gender is null
     or v_profile.emergency_name is null or v_profile.emergency_phone is null then
    raise exception 'PROFILE_REQUIRED';
  end if;
  if exists (select 1 from jsonb_each_text((select value from public.app_config where key = 'consent_versions')) v
             where not exists (select 1 from public.consents c
               where c.user_id = p_user and c.kind = v.key and c.version = v.value)) then
    raise exception 'CONSENT_REQUIRED';
  end if;

  select s.status, s.plan_id, p.price_fils into v_current
  from public.subscriptions s join public.plans p on p.id = s.plan_id
  where s.user_id = p_user and s.status in ('active','frozen') and s.ends_at > now();
  if found then
    if v_current.status = 'frozen' then raise exception 'PLAN_FROZEN'; end if;
    if v_current.plan_id = v_plan.id then raise exception 'ALREADY_SUBSCRIBED'; end if;
    if v_plan.price_fils <= coalesce(v_current.price_fils, 0) then raise exception 'NOT_AN_UPGRADE'; end if;
  end if;

  insert into public.subscriptions (user_id, plan_id, status) values (p_user, v_plan.id, 'pending')
  returning id into v_sub;
  return public.new_payment(v_sub, p_user, v_plan, p_provider,
                            case when v_current.plan_id is null then 'new' else 'upgrade' end);
end $$;

-- Returns nothing when this term already has a renewal in progress or paid.
create function create_renewal_payment(p_sub uuid, p_provider text)
returns setof public.payments language plpgsql security definer set search_path = '' as $$
declare v_sub public.subscriptions; v_plan public.plans;
begin
  select * into v_sub from public.subscriptions where id = p_sub for update;
  select * into v_plan from public.plans where id = v_sub.plan_id;
  if v_sub.status <> 'active' or v_sub.cancel_at_period_end or v_sub.gateway_token_ref is null
     or not v_plan.auto_renew or not v_plan.active then
    return;
  end if;
  if exists (select 1 from public.payments where subscription_id = p_sub and purpose = 'renewal'
             and created_at > v_sub.ends_at - interval '2 days') then
    return;
  end if;
  return next public.new_payment(p_sub, v_sub.user_id, v_plan, p_provider, 'renewal');
end $$;

-- Closes the current term of a subscription: unused visits are written off.
create function end_subscription(p_sub uuid, p_status public.subscription_status) returns void
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.visit_ledger (subscription_id, user_id, delta, reason)
  select id, user_id, -visits_left, 'expired' from public.subscriptions where id = p_sub and visits_left > 0;
  update public.subscriptions set status = p_status, visits_left = 0 where id = p_sub;
end $$;

-- The only way a plan is activated. The caller has already verified the signature.
create function apply_payment_event(
  p_provider text, p_event_id text, p_type text, p_gateway_ref text,
  p_amount_fils bigint, p_token_ref text, p_payload jsonb
) returns text language plpgsql security definer set search_path = '' as $$
declare
  v_pay public.payments; v_plan public.plans; v_sub public.subscriptions; v_old record;
  v_carry int := 0; v_event uuid;
begin
  if p_type not in ('paid','failed') then raise exception 'UNKNOWN_EVENT'; end if;

  -- Any error below rolls this back too, so the provider's retry is processed.
  insert into public.webhook_events (provider, event_id, payload, processed_at)
  values (p_provider, p_event_id, p_payload, now())
  on conflict (provider, event_id) do nothing returning id into v_event;
  if v_event is null then return 'duplicate'; end if;

  select * into v_pay from public.payments where provider = p_provider and gateway_ref = p_gateway_ref for update;
  if not found then raise exception 'UNKNOWN_PAYMENT'; end if;
  if v_pay.status not in ('pending','failed') then return 'ignored'; end if;

  if p_type = 'failed' then
    update public.payments set status = 'failed' where id = v_pay.id;
    return 'failed';
  end if;
  if p_amount_fils is distinct from v_pay.amount_fils then raise exception 'AMOUNT_MISMATCH'; end if;

  -- One activation at a time per member.
  perform 1 from public.profiles where user_id = v_pay.user_id for update;
  select * into v_plan from public.plans where id = v_pay.plan_id;
  select * into v_sub from public.subscriptions where id = v_pay.subscription_id for update;
  update public.payments set status = 'paid' where id = v_pay.id;

  if v_pay.purpose = 'renewal' and v_sub.status in ('active','frozen') then
    perform public.end_subscription(v_sub.id, v_sub.status);
    update public.subscriptions set
      visits_total = v_plan.visits, visits_left = v_plan.visits,
      ends_at = greatest(ends_at, now()) + make_interval(days => v_plan.duration_days)
    where id = v_sub.id;
    insert into public.visit_ledger (subscription_id, user_id, delta, reason)
    values (v_sub.id, v_sub.user_id, v_plan.visits, 'granted');
  else
    -- Replace any current plan, keeping its unused visits. Paid visits are never lost.
    for v_old in select id, visits_left from public.subscriptions
        where user_id = v_pay.user_id and status in ('active','frozen') for update loop
      v_carry := v_carry + v_old.visits_left;
      perform public.end_subscription(v_old.id, 'cancelled');
    end loop;
    update public.subscriptions set
      status = 'active', starts_at = now(),
      ends_at = now() + make_interval(days => v_plan.duration_days),
      visits_total = v_plan.visits + v_carry, visits_left = v_plan.visits + v_carry,
      gateway_token_ref = p_token_ref, cancel_at_period_end = false,
      frozen_from = null, frozen_to = null
    where id = v_sub.id;
    insert into public.visit_ledger (subscription_id, user_id, delta, reason)
    values (v_sub.id, v_sub.user_id, v_plan.visits + v_carry, 'granted');
  end if;

  insert into public.invoices (payment_id, net_fils, vat_fils, total_fils, trn, seller, buyer_name, description)
  select v_pay.id, v_pay.amount_fils - v_pay.vat_fils, v_pay.vat_fils, v_pay.amount_fils,
         c.value ->> 'trn', c.value, coalesce(p.full_name, ''), v_plan.name_en
  from public.app_config c, public.profiles p
  where c.key = 'invoice_seller' and p.user_id = v_pay.user_id;

  insert into public.notifications (user_id, channel, template, data)
  values (v_pay.user_id, 'email', 'receipt', jsonb_build_object('payment_id', v_pay.id));
  return 'activated';
end $$;

create function current_subscription_for_update(p_user uuid) returns public.subscriptions
language plpgsql security definer set search_path = '' as $$
declare v public.subscriptions;
begin
  select * into v from public.subscriptions
  where user_id = p_user and status in ('active','frozen') and ends_at > now() for update;
  if not found then raise exception 'NO_ACTIVE_PLAN'; end if;
  return v;
end $$;

create function set_auto_renew(p_user uuid, p_on boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare v public.subscriptions := public.current_subscription_for_update(p_user);
begin
  update public.subscriptions set cancel_at_period_end = not p_on where id = v.id;
end $$;

-- One freeze of 7-30 days in any 365, starting now, on plans that allow it.
create function freeze_subscription(p_user uuid, p_days int) returns void
language plpgsql security definer set search_path = '' as $$
declare v public.subscriptions := public.current_subscription_for_update(p_user);
begin
  if v.status = 'frozen' then raise exception 'PLAN_FROZEN'; end if;
  if not (select freeze_allowed from public.plans where id = v.plan_id) then
    raise exception 'FREEZE_NOT_ALLOWED';
  end if;
  if p_days is null or p_days not between 7 and 30 then raise exception 'FREEZE_LENGTH'; end if;
  if exists (select 1 from public.subscription_freezes
             where user_id = p_user and starts_at > now() - interval '365 days') then
    raise exception 'FREEZE_USED';
  end if;
  insert into public.subscription_freezes (subscription_id, user_id, starts_at, days)
  values (v.id, p_user, now(), p_days);
  update public.subscriptions set status = 'frozen', frozen_from = now(),
    frozen_to = now() + make_interval(days => p_days),
    ends_at = ends_at + make_interval(days => p_days)
  where id = v.id;
end $$;

-- Records a refund the provider has already made.
create function record_refund(p_payment uuid, p_amount_fils bigint, p_admin uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare v public.payments; v_total bigint;
begin
  if not exists (select 1 from public.profiles where user_id = p_admin and role = 'platform_admin') then
    raise exception 'ADMIN_ONLY';
  end if;
  select * into v from public.payments where id = p_payment for update;
  if v.status is null or v.status not in ('paid','part_refunded') then raise exception 'NOT_REFUNDABLE'; end if;
  v_total := v.refunded_fils + p_amount_fils;
  if p_amount_fils is null or p_amount_fils <= 0 or v_total > v.amount_fils then raise exception 'REFUND_AMOUNT'; end if;

  update public.payments set refunded_fils = v_total,
    status = case when v_total = v.amount_fils then 'refunded' else 'part_refunded' end
  where id = v.id;
  if v_total = v.amount_fils then
    perform public.end_subscription(v.subscription_id, 'cancelled');
  end if;
  insert into public.audit_log (actor_id, action, entity, entity_id, after)
  values (p_admin, 'REFUND', 'payments', v.id::text, jsonb_build_object('amount_fils', p_amount_fils));
end $$;

-- Run on a schedule: ends freezes, expires finished terms, returns renewals that are due.
create function run_subscription_maintenance()
returns table (subscription_id uuid, user_id uuid, gateway_token_ref text)
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_column
declare r record;
begin
  update public.subscriptions set status = 'active' where status = 'frozen' and frozen_to <= now();
  for r in select id from public.subscriptions where status = 'active' and ends_at <= now() for update skip locked loop
    perform public.end_subscription(r.id, 'expired');
  end loop;
  return query
    select s.id, s.user_id, s.gateway_token_ref
    from public.subscriptions s join public.plans p on p.id = s.plan_id
    where s.status = 'active' and not s.cancel_at_period_end and s.gateway_token_ref is not null
      and p.auto_renew and p.active and s.ends_at <= now() + interval '1 day';
end $$;

-- Server only. New functions are executable by PUBLIC unless revoked.
do $$ declare f regprocedure; begin
  for f in select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace
      and p.proname in ('new_payment','create_checkout_payment','create_renewal_payment','end_subscription',
        'apply_payment_event','current_subscription_for_update','set_auto_renew','freeze_subscription',
        'record_refund','run_subscription_maintenance') loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;

-- The app needs to know which payments belong to which plan, but never the saved card reference.
revoke select on subscriptions from authenticated;
grant select (id, user_id, plan_id, company_id, status, starts_at, ends_at, visits_total, visits_left,
              cancel_at_period_end, frozen_from, frozen_to, created_at) on subscriptions to authenticated;
