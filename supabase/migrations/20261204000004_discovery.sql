-- What a gym is paid is commercial data: readable only through admin functions and payout statements.
revoke select on gyms from authenticated;
grant select (id, name_en, name_ar, emirate, city, area, location, tier, visit_cost, women_only,
              amenities, status, created_at) on gyms to authenticated;

-- Dubai time. closes <= opens means the shift runs past midnight; equal means all day.
create function gym_is_open(p_gym uuid, p_at timestamptz default now()) returns boolean
language sql stable set search_path = '' as $$
  with t as (select p_at at time zone 'Asia/Dubai' as local)
  select exists (
    select 1 from public.gym_hours h, t
    where h.gym_id = p_gym and (
      (h.weekday = extract(isodow from t.local) and h.opens < h.closes
        and t.local::time >= h.opens and t.local::time < h.closes)
      or (h.weekday = extract(isodow from t.local) and h.opens >= h.closes
        and (t.local::time >= h.opens or h.opens = h.closes))
      or (h.weekday = extract(isodow from t.local - interval '1 day') and h.opens > h.closes
        and t.local::time < h.closes)
    ))
$$;

create function search_gyms(
  p_query text default null,
  p_emirate public.emirate default null,
  p_tier public.gym_tier default null,
  p_amenities text[] default null,
  p_open_now boolean default false,
  p_women_only boolean default false,
  p_lat double precision default null,
  p_lng double precision default null,
  p_radius_m integer default null,
  p_ids uuid[] default null,
  p_limit integer default 100
) returns table (
  id uuid, name_en text, name_ar text, emirate public.emirate, city text, area text,
  lat double precision, lng double precision, tier public.gym_tier, visit_cost integer,
  women_only boolean, amenities text[], distance_m double precision, open_now boolean, photo_path text
)
language sql stable security invoker set search_path = '' as $$
  with input as (
    select
      '%' || replace(replace(replace(nullif(btrim(p_query), ''), '\', '\\'), '%', '\%'), '_', '\_') || '%' as pattern,
      case when p_lat is not null and p_lng is not null then
        extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography end as here
  )
  select g.id, g.name_en, g.name_ar, g.emirate, g.city, g.area,
    extensions.st_y(g.location::extensions.geometry), extensions.st_x(g.location::extensions.geometry),
    g.tier, g.visit_cost, g.women_only, g.amenities,
    extensions.st_distance(g.location, i.here),
    public.gym_is_open(g.id),
    (select p.path from public.gym_photos p where p.gym_id = g.id order by p.position, p.created_at limit 1)
  from public.gyms g cross join input i
  where g.status = 'active'
    and (i.pattern is null or g.name_en ilike i.pattern or g.name_ar ilike i.pattern
         or g.city ilike i.pattern or g.area ilike i.pattern)
    and (p_emirate is null or g.emirate = p_emirate)
    and (p_tier is null or g.tier = p_tier)
    and (p_amenities is null or g.amenities @> p_amenities)
    and (not p_open_now or public.gym_is_open(g.id))
    and (not p_women_only or g.women_only or exists (
          select 1 from public.gym_rules r where r.gym_id = g.id and r.kind = 'women_only'))
    and (i.here is null or p_radius_m is null or extensions.st_dwithin(g.location, i.here, p_radius_m))
    and (p_ids is null or g.id = any (p_ids))
  order by extensions.st_distance(g.location, i.here) nulls last, g.name_en
  limit least(greatest(p_limit, 1), 500)
$$;

create function admin_list_gyms() returns table (
  id uuid, name_en text, name_ar text, emirate public.emirate, city text, area text,
  lat double precision, lng double precision, tier public.gym_tier, visit_cost integer,
  payout_fils bigint, women_only boolean, amenities text[], status public.gym_status
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'ADMIN_ONLY'; end if;
  return query select g.id, g.name_en, g.name_ar, g.emirate, g.city, g.area,
    extensions.st_y(g.location::extensions.geometry), extensions.st_x(g.location::extensions.geometry),
    g.tier, g.visit_cost, g.payout_fils, g.women_only, g.amenities, g.status
  from public.gyms g order by g.status, g.name_en;
end $$;

-- Creates (no id) or updates a gym. Status is changed separately; new gyms are pending.
create function admin_save_gym(p jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_id uuid := coalesce((p ->> 'id')::uuid, gen_random_uuid());
  v_lat double precision := (p ->> 'lat')::double precision;
  v_lng double precision := (p ->> 'lng')::double precision;
  v_tier public.gym_tier := (p ->> 'tier')::public.gym_tier;
begin
  if not public.is_admin() then raise exception 'ADMIN_ONLY'; end if;
  if v_lat is null or v_lng is null or v_lat not between 22.4 and 26.5 or v_lng not between 51.0 and 56.7 then
    raise exception 'OUTSIDE_UAE';
  end if;
  insert into public.gyms as g (id, name_en, name_ar, emirate, city, area, location, tier, visit_cost,
                                payout_fils, women_only, amenities)
  values (v_id, p ->> 'name_en', p ->> 'name_ar', (p ->> 'emirate')::public.emirate, p ->> 'city', p ->> 'area',
    extensions.st_setsrid(extensions.st_makepoint(v_lng, v_lat), 4326)::extensions.geography,
    v_tier, case v_tier when 'premium' then 2 else 1 end, (p ->> 'payout_fils')::bigint,
    coalesce((p ->> 'women_only')::boolean, false),
    array(select jsonb_array_elements_text(coalesce(p -> 'amenities', '[]'))))
  on conflict (id) do update set
    name_en = excluded.name_en, name_ar = excluded.name_ar, emirate = excluded.emirate, city = excluded.city,
    area = excluded.area, location = excluded.location, tier = excluded.tier, visit_cost = excluded.visit_cost,
    payout_fils = excluded.payout_fils, women_only = excluded.women_only, amenities = excluded.amenities;
  return v_id;
end $$;

create function admin_set_gym_hours(p_gym uuid, p_hours jsonb) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'ADMIN_ONLY'; end if;
  delete from public.gym_hours where gym_id = p_gym;
  insert into public.gym_hours (gym_id, weekday, opens, closes)
  select p_gym, h.weekday, h.opens, h.closes
  from jsonb_to_recordset(p_hours) as h(weekday int, opens time, closes time);
end $$;

grant execute on function gym_is_open(uuid, timestamptz),
  search_gyms(text, public.emirate, public.gym_tier, text[], boolean, boolean, double precision,
              double precision, integer, uuid[], integer),
  admin_list_gyms(), admin_save_gym(jsonb), admin_set_gym_hours(uuid, jsonb) to authenticated;
revoke execute on function gym_is_open(uuid, timestamptz), admin_list_gyms(), admin_save_gym(jsonb),
  admin_set_gym_hours(uuid, jsonb) from public, anon;
revoke execute on function search_gyms(text, public.emirate, public.gym_tier, text[], boolean, boolean,
  double precision, double precision, integer, uuid[], integer) from public, anon;
