-- Check-in rules. Every function here is server only: the Edge Functions verify who is calling.

create index on checkins (user_id, status);
create unique index checkins_one_per_token on checkins (jti) where jti is not null;

create function cfg_int(p_key text) returns int
language sql stable set search_path = '' as
$$ select (value #>> '{}')::int from public.app_config where key = p_key $$;

create function rate_limit_hit(p_key text, p_max int, p_window_seconds int) returns boolean
language plpgsql security definer set search_path = '' as $$
declare v_hits int;
begin
  insert into public.rate_limits as r (key, window_start, hits)
  values (p_key, to_timestamp(floor(extract(epoch from now()) / p_window_seconds) * p_window_seconds), 1)
  on conflict (key, window_start) do update set hits = r.hits + 1
  returning hits into v_hits;
  return v_hits <= p_max;
end $$;

create function flag_fraud(p_user uuid, p_gym uuid, p_checkin uuid, p_kind text) returns void
language sql security definer set search_path = '' as
$$ insert into public.fraud_flags (user_id, gym_id, checkin_id, kind) values (p_user, p_gym, p_checkin, p_kind) $$;

-- One active phone per member; changing it is limited by a cooldown.
create function bind_device(p_user uuid, p_hash text, p_platform text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare v public.devices; v_id uuid;
begin
  -- Serialises concurrent binds by one member.
  perform 1 from public.profiles where user_id = p_user for update;
  select * into v from public.devices where user_id = p_user and active;
  if v.id is not null then
    if v.device_hash = p_hash then return v.id; end if;
    if v.bound_at > now() - make_interval(hours => public.cfg_int('device_change_cooldown_hours')) then
      raise exception 'DEVICE_COOLDOWN';
    end if;
    update public.devices set active = false, revoked_at = now() where id = v.id;
    perform public.flag_fraud(p_user, null, null, 'device_changed');
  end if;
  insert into public.devices (user_id, device_hash, platform) values (p_user, p_hash, p_platform)
  returning id into v_id;
  return v_id;
end $$;

create function issue_checkin_token(
  p_user uuid, p_hash text, p_platform text, p_lat double precision, p_lng double precision, p_accuracy_m real
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v_device public.devices; v_sub public.subscriptions; v_jti uuid := gen_random_uuid(); v_expires timestamptz;
begin
  if not public.rate_limit_hit('token:' || p_user, 10, 60) then raise exception 'RATE_LIMITED'; end if;
  if not exists (select 1 from public.profiles
                 where user_id = p_user and deleted_at is null and photo_path is not null) then
    raise exception 'PHOTO_REQUIRED';
  end if;
  select * into v_sub from public.subscriptions
  where user_id = p_user and status in ('active','frozen') and ends_at > now();
  if v_sub.id is null then raise exception 'NO_PLAN'; end if;
  if v_sub.status = 'frozen' and v_sub.frozen_to > now() then raise exception 'PLAN_FROZEN'; end if;

  select * into v_device from public.devices where user_id = p_user and active;
  if v_device.id is null then
    perform public.bind_device(p_user, p_hash, p_platform);
    select * into v_device from public.devices where user_id = p_user and active;
  elsif v_device.device_hash <> p_hash then
    raise exception 'WRONG_DEVICE';
  end if;

  v_expires := now() + make_interval(secs => public.cfg_int('token_ttl_seconds'));
  insert into public.checkin_tokens (jti, user_id, device_id, lat, lng, accuracy_m, expires_at)
  values (v_jti, p_user, v_device.id, p_lat, p_lng, p_accuracy_m, v_expires);
  return jsonb_build_object('jti', v_jti, 'user_id', p_user, 'expires_at', v_expires);
end $$;

-- True when a time rule covers the given Dubai moment. Like opening hours, ends <= starts wraps midnight.
create function rule_applies(r public.gym_rules, p_local timestamp) returns boolean
language sql immutable set search_path = '' as $$
  select (r.weekday is null or r.weekday = extract(isodow from p_local))
    and (r.on_date is null or r.on_date = p_local::date)
    and (r.starts is null or r.ends is null
         or case when r.starts < r.ends then p_local::time >= r.starts and p_local::time < r.ends
                 else p_local::time >= r.starts or p_local::time < r.ends end)
$$;

-- The business rules. Returns a reason code, or null when the visit is allowed.
create function checkin_rejection(p_user uuid, p_gym uuid, p_at timestamptz) returns text
language plpgsql stable security definer set search_path = '' as $$
declare
  g public.gyms; s public.subscriptions; v_gender public.gender;
  v_local timestamp := p_at at time zone 'Asia/Dubai';
begin
  select * into g from public.gyms where id = p_gym;
  if g.status is distinct from 'active' then return 'GYM_INACTIVE'; end if;
  select * into s from public.subscriptions
  where user_id = p_user and status in ('active','frozen') and ends_at > p_at;
  if s.id is null or s.starts_at > p_at then return 'NO_PLAN'; end if;
  if s.status = 'frozen' and s.frozen_to > p_at then return 'PLAN_FROZEN'; end if;
  if s.visits_left < g.visit_cost then return 'NOT_ENOUGH_VISITS'; end if;

  if (select count(*) from public.checkins where user_id = p_user and status = 'accepted'
        and dubai_day = v_local::date) >= public.cfg_int('max_checkins_per_day') then
    return 'DAILY_LIMIT';
  end if;
  if (select count(*) from public.checkins where user_id = p_user and gym_id = p_gym and status = 'accepted'
        and accepted_at > p_at - interval '30 days') >= public.cfg_int('max_same_gym_per_30_days') then
    return 'GYM_LIMIT';
  end if;

  if exists (select 1 from public.gym_rules r
             where r.gym_id = p_gym and r.kind = 'blackout' and public.rule_applies(r, v_local)) then
    return 'BLACKOUT';
  end if;
  -- Capacity is accepted pass check-ins per clock hour: nobody checks out, so occupancy is unknown.
  if exists (select 1 from public.gym_rules r
             where r.gym_id = p_gym and r.kind = 'capacity' and public.rule_applies(r, v_local)
               and r.hourly_capacity <= (select count(*) from public.checkins c
                 where c.gym_id = p_gym and c.status = 'accepted'
                   and date_trunc('hour', c.accepted_at) = date_trunc('hour', p_at))) then
    return 'CAPACITY_FULL';
  end if;

  select gender into v_gender from public.profiles where user_id = p_user;
  if v_gender is distinct from 'female' and (g.women_only or exists (select 1 from public.gym_rules r
       where r.gym_id = p_gym and r.kind = 'women_only' and public.rule_applies(r, v_local))) then
    return 'WOMEN_ONLY';
  end if;
  if v_gender is distinct from 'male' and exists (select 1 from public.gym_rules r
       where r.gym_id = p_gym and r.kind = 'men_only' and public.rule_applies(r, v_local)) then
    return 'MEN_ONLY';
  end if;
  return null;
end $$;

create function require_staff(p_staff uuid, p_gym uuid) returns void
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.gym_staff where user_id = p_staff and gym_id = p_gym and active) then
    raise exception 'STAFF_NOT_ASSIGNED';
  end if;
end $$;

-- First scan: uses up the token, checks every rule, and holds a pending check-in for staff to confirm.
create function scan_checkin(p_jti uuid, p_staff uuid, p_gym uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  t public.checkin_tokens; g public.gyms; p public.profiles; v_reason text; v_distance real;
  v_id uuid; v_expires timestamptz;
begin
  perform public.require_staff(p_staff, p_gym);
  select * into t from public.checkin_tokens where jti = p_jti for update;
  if t.jti is null then raise exception 'TOKEN_INVALID'; end if;
  if t.used_at is not null then
    perform public.flag_fraud(t.user_id, p_gym, null, 'token_reused');
    return jsonb_build_object('result', 'rejected', 'reason', 'TOKEN_USED');
  end if;
  update public.checkin_tokens set used_at = now() where jti = p_jti;

  select * into g from public.gyms where id = p_gym;
  if t.lat is not null and t.lng is not null then
    v_distance := extensions.st_distance(g.location,
      extensions.st_setsrid(extensions.st_makepoint(t.lng, t.lat), 4326)::extensions.geography);
  end if;

  v_reason := case
    when t.expires_at <= now() then 'TOKEN_EXPIRED'
    when not exists (select 1 from public.devices where id = t.device_id and active) then 'WRONG_DEVICE'
    else public.checkin_rejection(t.user_id, p_gym, now())
  end;
  if v_reason is null and v_distance > public.cfg_int('geofence_metres') then
    v_reason := 'TOO_FAR';
    perform public.flag_fraud(t.user_id, p_gym, null, 'outside_geofence');
  end if;

  v_expires := now() + make_interval(secs => public.cfg_int('pending_checkin_seconds'));
  insert into public.checkins (user_id, gym_id, staff_id, jti, status, reason, distance_m, expires_at)
  values (t.user_id, p_gym, p_staff, p_jti,
          (case when v_reason is null then 'pending' else 'rejected' end)::public.checkin_status,
          v_reason, v_distance, v_expires)
  returning id into v_id;
  if v_reason is not null then
    return jsonb_build_object('result', 'rejected', 'reason', v_reason, 'checkin_id', v_id);
  end if;

  select * into p from public.profiles where user_id = t.user_id;
  return jsonb_build_object('result', 'pending', 'checkin_id', v_id, 'name', p.full_name,
    'photo_path', p.photo_path, 'needs_override', v_distance is null,
    'visit_cost', g.visit_cost, 'expires_at', v_expires);
end $$;

-- Deducts a pending check-in. Rules are re-checked while the subscription row is locked.
create function accept_checkin(p_checkin uuid, p_at timestamptz) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare c public.checkins; g public.gyms; s public.subscriptions; v_reason text;
begin
  select * into c from public.checkins where id = p_checkin;
  select * into g from public.gyms where id = c.gym_id;
  select * into s from public.subscriptions
  where user_id = c.user_id and status in ('active','frozen') for update;

  v_reason := public.checkin_rejection(c.user_id, c.gym_id, p_at);
  if v_reason is not null then
    update public.checkins set status = 'rejected', reason = v_reason where id = c.id;
    return jsonb_build_object('result', 'rejected', 'reason', v_reason);
  end if;

  update public.subscriptions set visits_left = visits_left - g.visit_cost where id = s.id;
  update public.checkins set status = 'accepted', subscription_id = s.id, visit_cost = g.visit_cost,
    payout_fils = g.payout_fils, accepted_at = p_at, dubai_day = (p_at at time zone 'Asia/Dubai')::date
  where id = c.id;
  insert into public.visit_ledger (subscription_id, user_id, checkin_id, delta, reason)
  values (s.id, c.user_id, c.id, -g.visit_cost, 'used');
  insert into public.notifications (user_id, channel, template, data)
  values (c.user_id, 'push', 'checkin_accepted',
          jsonb_build_object('checkin_id', c.id, 'gym_id', g.id, 'visits_left', s.visits_left - g.visit_cost));
  return jsonb_build_object('result', 'accepted', 'visits_left', s.visits_left - g.visit_cost);
end $$;

create function confirm_checkin(p_checkin uuid, p_staff uuid, p_key uuid, p_override boolean) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare c public.checkins; v jsonb;
begin
  select * into c from public.checkins where id = p_checkin for update;
  if c.id is null then raise exception 'UNKNOWN_CHECKIN'; end if;
  perform public.require_staff(p_staff, c.gym_id);
  if p_key is null then raise exception 'INVALID_INPUT'; end if;

  if c.status = 'accepted' and c.idempotency_key = p_key then
    return jsonb_build_object('result', 'accepted',
      'visits_left', (select visits_left from public.subscriptions where id = c.subscription_id));
  end if;
  if c.status <> 'pending' then raise exception 'ALREADY_DECIDED'; end if;

  if c.expires_at <= now() then
    update public.checkins set status = 'expired', reason = 'PENDING_EXPIRED' where id = c.id;
    return jsonb_build_object('result', 'rejected', 'reason', 'PENDING_EXPIRED');
  end if;
  if not exists (select 1 from public.checkin_tokens t join public.devices d on d.id = t.device_id
                 where t.jti = c.jti and d.active) then
    update public.checkins set status = 'rejected', reason = 'WRONG_DEVICE' where id = c.id;
    return jsonb_build_object('result', 'rejected', 'reason', 'WRONG_DEVICE');
  end if;
  if c.distance_m is null and p_override is not true then raise exception 'OVERRIDE_REQUIRED'; end if;

  update public.checkins set staff_id = p_staff, idempotency_key = p_key,
    staff_override = c.distance_m is null where id = c.id;
  v := public.accept_checkin(c.id, now());
  if c.distance_m is null and v ->> 'result' = 'accepted' then
    perform public.flag_fraud(c.user_id, c.gym_id, c.id, 'no_location_override');
  end if;
  return v;
end $$;

create function decline_checkin(p_checkin uuid, p_staff uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare c public.checkins;
begin
  select * into c from public.checkins where id = p_checkin for update;
  if c.id is null then raise exception 'UNKNOWN_CHECKIN'; end if;
  perform public.require_staff(p_staff, c.gym_id);
  if c.status <> 'pending' then raise exception 'ALREADY_DECIDED'; end if;
  update public.checkins set status = 'rejected', reason = 'STAFF_DECLINED' where id = c.id;
  return jsonb_build_object('result', 'rejected', 'reason', 'STAFF_DECLINED');
end $$;

-- Fallback when the member's phone has no data: staff file it, the member confirms later.
create function create_manual_request(p_staff uuid, p_gym uuid, p_phone text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v_user uuid; v_id uuid;
begin
  perform public.require_staff(p_staff, p_gym);
  -- Limits guessing which phone numbers belong to members.
  if not public.rate_limit_hit('manual:' || p_staff, 10, 3600) then raise exception 'RATE_LIMITED'; end if;
  -- Compared as digits: auth stores phones without the leading plus.
  select user_id into v_user from public.profiles
  where regexp_replace(phone, '\D', '', 'g') = regexp_replace(p_phone, '\D', '', 'g') and deleted_at is null;
  if v_user is null then raise exception 'MEMBER_NOT_FOUND'; end if;
  insert into public.manual_requests (user_id, gym_id, staff_id, requested_at)
  values (v_user, p_gym, p_staff, now()) returning id into v_id;
  insert into public.notifications (user_id, channel, template, data)
  values (v_user, 'push', 'manual_request', jsonb_build_object('request_id', v_id, 'gym_id', p_gym));
  return jsonb_build_object('request_id', v_id);
end $$;

create function respond_manual_request(p_user uuid, p_request uuid, p_accept boolean) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare m public.manual_requests; v_id uuid; v jsonb;
begin
  select * into m from public.manual_requests where id = p_request and user_id = p_user for update;
  if m.id is null then raise exception 'UNKNOWN_REQUEST'; end if;
  if m.status <> 'waiting' then raise exception 'ALREADY_DECIDED'; end if;
  if m.requested_at <= now() - make_interval(hours => public.cfg_int('manual_request_hours')) then
    update public.manual_requests set status = 'expired' where id = m.id;
    return jsonb_build_object('result', 'rejected', 'reason', 'REQUEST_EXPIRED');
  end if;
  if p_accept is not true then
    update public.manual_requests set status = 'rejected' where id = m.id;
    return jsonb_build_object('result', 'rejected', 'reason', 'MEMBER_DECLINED');
  end if;

  -- Rules apply as of the time staff filed the request.
  insert into public.checkins (user_id, gym_id, staff_id, status)
  values (m.user_id, m.gym_id, m.staff_id, 'pending') returning id into v_id;
  v := public.accept_checkin(v_id, m.requested_at);
  update public.manual_requests set checkin_id = v_id,
    status = case when v ->> 'result' = 'accepted' then 'confirmed' else 'rejected' end where id = m.id;
  perform public.flag_fraud(m.user_id, m.gym_id, v_id, 'manual_request');
  return v;
end $$;

do $$ declare f regprocedure; begin
  for f in select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace
      and p.proname in ('cfg_int','rate_limit_hit','flag_fraud','bind_device','issue_checkin_token','rule_applies',
        'checkin_rejection','require_staff','scan_checkin','accept_checkin','confirm_checkin','decline_checkin',
        'create_manual_request','respond_manual_request') loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;

-- What a gym is paid stays private here too.
revoke select on checkins from authenticated;
grant select (id, user_id, subscription_id, gym_id, staff_id, status, reason, visit_cost, distance_m,
              staff_override, expires_at, accepted_at, dubai_day, created_at) on checkins to authenticated;
