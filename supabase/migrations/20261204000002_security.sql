-- Helpers are security definer so policies do not recurse through RLS.
create function current_role_name() returns user_role
language sql stable security definer set search_path = '' as
$$ select role from public.profiles where user_id = auth.uid() and deleted_at is null $$;

create function is_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select coalesce(public.current_role_name() = 'platform_admin', false) $$;

create function staff_gym_ids() returns setof uuid
language sql stable security definer set search_path = '' as
$$ select gym_id from public.gym_staff where user_id = auth.uid() and active $$;

create function manager_gym_ids() returns setof uuid
language sql stable security definer set search_path = '' as
$$ select gym_id from public.gym_staff where user_id = auth.uid() and active and role = 'manager' $$;

create function admin_company_ids() returns setof uuid
language sql stable security definer set search_path = '' as
$$ select company_id from public.company_members
   where user_id = auth.uid() and role = 'admin' and invite_status = 'accepted' $$;

create function member_company_ids() returns setof uuid
language sql stable security definer set search_path = '' as
$$ select company_id from public.company_members where user_id = auth.uid() and invite_status <> 'removed' $$;

-- Profiles follow auth.users. The phone is copied only once confirmed.
create function sync_profile() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (user_id, phone)
  values (new.id, case when new.phone_confirmed_at is not null then nullif(new.phone, '') end)
  on conflict (user_id) do update set phone = excluded.phone;
  return new;
end $$;
create trigger on_auth_user after insert or update of phone, phone_confirmed_at on auth.users
for each row execute function sync_profile();

create function check_adult() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.dob is not null and new.dob > ((now() at time zone 'Asia/Dubai')::date - interval '18 years')::date then
    raise exception 'UNDERAGE';
  end if;
  return new;
end $$;
create trigger profiles_adult before insert or update of dob on profiles
for each row execute function check_adult();

create function guard_gym_fields() returns trigger
language plpgsql set search_path = '' as $$
begin
  if auth.uid() is not null and not public.is_admin() and
     (new.tier, new.visit_cost, new.payout_fils, new.status, new.emirate, new.location::text)
     is distinct from (old.tier, old.visit_cost, old.payout_fils, old.status, old.emirate, old.location::text) then
    raise exception 'ADMIN_ONLY';
  end if;
  return new;
end $$;
create trigger gyms_guard before update on gyms for each row execute function guard_gym_fields();

-- Gym assignment drives the app role. Company and platform admins keep theirs.
create function sync_staff_role() returns trigger
language plpgsql security definer set search_path = '' as $$
declare uid uuid := case when tg_op = 'DELETE' then old.user_id else new.user_id end;
begin
  update public.profiles p set role = (case
      when exists (select 1 from public.gym_staff s where s.user_id = uid and s.active and s.role = 'manager') then 'gym_manager'
      when exists (select 1 from public.gym_staff s where s.user_id = uid and s.active) then 'gym_staff'
      else 'member' end)::public.user_role
  where p.user_id = uid and p.role in ('member','gym_staff','gym_manager');
  return null;
end $$;
create trigger gym_staff_role after insert or update or delete on gym_staff
for each row execute function sync_staff_role();

create function audit_admin() returns trigger
language plpgsql security definer set search_path = '' as $$
declare o jsonb; n jsonb;
begin
  if public.is_admin() then
    if tg_op <> 'INSERT' then o := to_jsonb(old); end if;
    if tg_op <> 'DELETE' then n := to_jsonb(new); end if;
    insert into public.audit_log (actor_id, action, entity, entity_id, before, after)
    values (auth.uid(), tg_op, tg_table_name, coalesce(n, o) ->> 'id', o, n);
  end if;
  return null;
end $$;

do $$ declare t text; begin
  foreach t in array array['gyms','gym_hours','gym_rules','gym_photos','gym_staff','plans',
                           'companies','company_members','tickets','reviews','fraud_flags','app_config'] loop
    execute format('create trigger audit_%1$s after insert or update or delete on %1$I
                    for each row execute function audit_admin()', t);
  end loop;
end $$;

create function current_consent_versions() returns jsonb
language sql stable security definer set search_path = '' as
$$ select value from public.app_config where key = 'consent_versions' $$;

create function has_current_consents() returns boolean
language sql stable security definer set search_path = '' as $$
  select not exists (
    select 1 from jsonb_each_text(public.current_consent_versions()) v
    where not exists (select 1 from public.consents c
      where c.user_id = auth.uid() and c.kind = v.key and c.version = v.value))
$$;

create function accept_consents(p_versions jsonb) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'NOT_SIGNED_IN'; end if;
  if p_versions is distinct from public.current_consent_versions() then raise exception 'STALE_CONSENT'; end if;
  insert into public.consents (user_id, kind, version)
  select auth.uid(), key, value from jsonb_each_text(p_versions)
  on conflict do nothing;
end $$;

-- Lock everything down, then grant only what each policy needs.
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
revoke execute on all functions in schema public from public, anon, authenticated;
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke execute on functions from public, anon, authenticated;
revoke update, delete, truncate on audit_log from service_role;

grant execute on function current_role_name(), is_admin(), staff_gym_ids(), manager_gym_ids(),
  admin_company_ids(), member_company_ids(), current_consent_versions(), has_current_consents(),
  accept_consents(jsonb) to authenticated;

do $$ declare t text; begin
  for t in select tablename from pg_tables where schemaname = 'public' and tablename <> 'spatial_ref_sys' loop
    execute format('alter table %I enable row level security', t);
  end loop;
end $$;

-- Read access
grant select on profiles, devices, gyms, gym_hours, gym_rules, gym_photos, gym_staff, plans, companies,
  company_members, subscriptions, subscription_freezes, payments, invoices, checkins, visit_ledger,
  payouts, reviews, trips, favourites, tickets, consents, manual_requests, notifications, fraud_flags,
  deletion_requests, app_config, audit_log to authenticated;

-- Writes allowed to clients. Money, visits, devices and roles change only on the server.
grant update (full_name, dob, gender, emergency_name, emergency_phone, photo_path, locale) on profiles to authenticated;
grant insert, update, delete on gyms, gym_hours, gym_rules, gym_photos, gym_staff, plans, companies,
  company_members, favourites, trips, app_config to authenticated;
grant insert, update on tickets to authenticated;
grant update on reviews, fraud_flags to authenticated;

create policy read on profiles for select to authenticated using (user_id = auth.uid() or is_admin());
create policy edit on profiles for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy read on gyms for select to authenticated
  using (status = 'active' or id in (select staff_gym_ids()) or is_admin());
create policy admin on gyms for all to authenticated using (is_admin()) with check (is_admin());
create policy manage on gyms for update to authenticated
  using (id in (select manager_gym_ids())) with check (id in (select manager_gym_ids()));

do $$ declare t text; begin
  foreach t in array array['gym_hours','gym_rules','gym_photos'] loop
    execute format('create policy read on %I for select to authenticated using (gym_id in (select id from public.gyms))', t);
    execute format('create policy manage on %I for all to authenticated
      using (gym_id in (select manager_gym_ids()) or is_admin())
      with check (gym_id in (select manager_gym_ids()) or is_admin())', t);
  end loop;
  foreach t in array array['devices','subscription_freezes','visit_ledger','consents','notifications','deletion_requests'] loop
    execute format('create policy read on %I for select to authenticated using (user_id = auth.uid() or is_admin())', t);
  end loop;
end $$;

create policy read on gym_staff for select to authenticated
  using (user_id = auth.uid() or gym_id in (select manager_gym_ids()) or is_admin());
create policy manage on gym_staff for all to authenticated
  using (is_admin() or (role = 'staff' and gym_id in (select manager_gym_ids())))
  with check (is_admin() or (role = 'staff' and gym_id in (select manager_gym_ids())));

create policy read on plans for select to authenticated using (active or is_admin());
create policy admin on plans for all to authenticated using (is_admin()) with check (is_admin());

create policy read on companies for select to authenticated
  using (id in (select member_company_ids()) or is_admin());
create policy admin on companies for all to authenticated using (is_admin()) with check (is_admin());
create policy read on company_members for select to authenticated
  using (user_id = auth.uid() or company_id in (select admin_company_ids()) or is_admin());
create policy admin on company_members for all to authenticated using (is_admin()) with check (is_admin());

create policy read on subscriptions for select to authenticated
  using (user_id = auth.uid() or company_id in (select admin_company_ids()) or is_admin());
-- The subqueries run under the subscriptions and payments policies above.
create policy read on payments for select to authenticated
  using (user_id = auth.uid() or subscription_id in (select id from subscriptions) or is_admin());
create policy read on invoices for select to authenticated using (payment_id in (select id from payments));

create policy read on checkins for select to authenticated using (
  user_id = auth.uid() or is_admin() or gym_id in (select manager_gym_ids())
  or (gym_id in (select staff_gym_ids())
      and (created_at at time zone 'Asia/Dubai')::date = (now() at time zone 'Asia/Dubai')::date));

create policy read on payouts for select to authenticated using (gym_id in (select manager_gym_ids()) or is_admin());

create policy own on favourites for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own on trips for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy read on tickets for select to authenticated
  using (user_id = auth.uid() or gym_id in (select manager_gym_ids()) or is_admin());
create policy open on tickets for insert to authenticated with check (user_id = auth.uid() and status = 'open');
create policy admin on tickets for update to authenticated using (is_admin()) with check (is_admin());

create policy read on reviews for select to authenticated using (user_id = auth.uid() or is_admin());
create policy admin on reviews for update to authenticated using (is_admin()) with check (is_admin());

create policy read on manual_requests for select to authenticated
  using (user_id = auth.uid() or gym_id in (select staff_gym_ids()) or is_admin());
create policy read on fraud_flags for select to authenticated using (is_admin());
create policy admin on fraud_flags for update to authenticated using (is_admin()) with check (is_admin());
create policy admin on app_config for all to authenticated using (is_admin()) with check (is_admin());
create policy read on audit_log for select to authenticated using (is_admin());
-- checkin_tokens, webhook_events, rate_limits: no grants and no policies (server only).
