create schema if not exists extensions;
create extension if not exists postgis with schema extensions;

create type user_role as enum ('member','gym_staff','gym_manager','company_admin','platform_admin');
create type gender as enum ('female','male');
create type emirate as enum ('abu_dhabi','dubai','sharjah','ajman','umm_al_quwain','ras_al_khaimah','fujairah');
create type gym_tier as enum ('standard','premium');
create type gym_status as enum ('pending','active','suspended');
create type subscription_status as enum ('pending','active','frozen','expired','cancelled');
create type checkin_status as enum ('pending','accepted','rejected','expired','reversed');

create table profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role user_role not null default 'member',
  full_name text check (char_length(full_name) between 1 and 120),
  phone text unique,
  dob date,
  gender gender,
  photo_path text,
  emergency_name text,
  emergency_phone text,
  locale text not null default 'en' check (locale in ('en','ar')),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  check (photo_path is null or photo_path like user_id::text || '/%')
);

create table devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade,
  device_hash text not null,
  platform text,
  push_token text,
  active boolean not null default true,
  bound_at timestamptz not null default now(),
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);
create unique index devices_one_active on devices (user_id) where active;

create table gyms (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_ar text not null,
  emirate emirate not null,
  city text not null,
  area text not null,
  location extensions.geography(Point, 4326) not null,
  tier gym_tier not null default 'standard',
  visit_cost int not null default 1 check (visit_cost > 0),
  payout_fils bigint not null check (payout_fils >= 0),
  women_only boolean not null default false,
  amenities text[] not null default '{}',
  status gym_status not null default 'pending',
  created_at timestamptz not null default now()
);
create index gyms_location_idx on gyms using gist (location);
create index gyms_filter_idx on gyms (emirate, status, tier);
create index gyms_amenities_idx on gyms using gin (amenities);

create table gym_hours (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references gyms on delete cascade,
  weekday int not null check (weekday between 1 and 7), -- ISO, 1 = Monday
  opens time not null,
  closes time not null,
  created_at timestamptz not null default now()
);
create index on gym_hours (gym_id, weekday);

create table gym_rules (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references gyms on delete cascade,
  kind text not null check (kind in ('blackout','capacity','women_only','men_only')),
  weekday int check (weekday between 1 and 7),
  on_date date,
  starts time,
  ends time,
  hourly_capacity int check (hourly_capacity >= 0),
  created_at timestamptz not null default now()
);
create index on gym_rules (gym_id);

create table gym_photos (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references gyms on delete cascade,
  path text not null,
  position int not null default 0,
  created_at timestamptz not null default now()
);

create table gym_staff (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references gyms on delete cascade,
  user_id uuid not null references profiles on delete cascade,
  role text not null check (role in ('staff','manager')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (gym_id, user_id)
);
create index on gym_staff (user_id) where active;

create table plans (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name_en text not null,
  name_ar text not null,
  price_fils bigint check (price_fils >= 0),      -- null = quoted per contract
  vat_rate_bp int not null default 500,
  visits int check (visits > 0),                   -- null = pooled by contract
  duration_days int not null check (duration_days > 0),
  auto_renew boolean not null default false,
  freeze_allowed boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table companies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  trn text,
  pooled_visits int not null default 0 check (pooled_visits >= 0),
  seats int not null default 0 check (seats >= 0),
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);

create table company_members (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies on delete cascade,
  user_id uuid not null references profiles on delete cascade,
  role text not null default 'employee' check (role in ('employee','admin')),
  invite_status text not null default 'invited' check (invite_status in ('invited','accepted','removed')),
  created_at timestamptz not null default now(),
  unique (company_id, user_id)
);

create table subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles,
  plan_id uuid not null references plans,
  company_id uuid references companies,
  status subscription_status not null default 'pending',
  starts_at timestamptz,
  ends_at timestamptz,
  visits_total int not null default 0 check (visits_total >= 0),
  visits_left int not null default 0 check (visits_left >= 0),
  cancel_at_period_end boolean not null default false,
  frozen_from timestamptz,
  frozen_to timestamptz,
  gateway_token_ref text,
  created_at timestamptz not null default now()
);
create unique index subscriptions_one_current on subscriptions (user_id) where status in ('active','frozen');
create index on subscriptions (user_id, created_at desc);
create index on subscriptions (ends_at) where status in ('active','frozen');

create table subscription_freezes (
  id uuid primary key default gen_random_uuid(),
  subscription_id uuid not null references subscriptions,
  user_id uuid not null references profiles,
  starts_at timestamptz not null,
  days int not null check (days between 7 and 30),
  created_at timestamptz not null default now()
);

create table payments (
  id uuid primary key default gen_random_uuid(),
  subscription_id uuid not null references subscriptions,
  user_id uuid not null references profiles,
  provider text not null,
  gateway_ref text not null,
  amount_fils bigint not null check (amount_fils >= 0),
  vat_fils bigint not null check (vat_fils >= 0),
  status text not null check (status in ('pending','paid','failed','refunded','part_refunded')),
  refunded_fils bigint not null default 0 check (refunded_fils between 0 and amount_fils),
  created_at timestamptz not null default now(),
  unique (provider, gateway_ref)
);
create index on payments (user_id);

create sequence invoice_number_seq;
create table invoices (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null unique references payments,
  number bigint not null unique default nextval('invoice_number_seq'),
  net_fils bigint not null,
  vat_fils bigint not null,
  total_fils bigint not null check (total_fils = net_fils + vat_fils),
  trn text,
  pdf_path text,
  created_at timestamptz not null default now()
);

create table webhook_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  event_id text not null,
  payload jsonb not null,
  processed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (provider, event_id)
);

create table checkin_tokens (
  jti uuid primary key,
  user_id uuid not null references profiles on delete cascade,
  device_id uuid not null references devices on delete cascade,
  lat double precision,
  lng double precision,
  accuracy_m real,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null default now()
);
create index on checkin_tokens (expires_at);

create table checkins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles,
  subscription_id uuid references subscriptions,
  gym_id uuid not null references gyms,
  staff_id uuid references profiles,
  jti uuid,
  status checkin_status not null,
  reason text,
  visit_cost int not null default 0,
  payout_fils bigint not null default 0,
  distance_m real,
  staff_override boolean not null default false,
  idempotency_key uuid unique,
  expires_at timestamptz,
  accepted_at timestamptz,
  dubai_day date,
  created_at timestamptz not null default now()
);
-- Daily limit (app_config.max_checkins_per_day = 1). Raising it means dropping this index.
create unique index checkins_one_per_day on checkins (user_id, dubai_day) where status = 'accepted';
create index on checkins (user_id, gym_id, accepted_at);
create index on checkins (gym_id, accepted_at);
create index on checkins (gym_id, created_at);

create table visit_ledger (
  id uuid primary key default gen_random_uuid(),
  subscription_id uuid not null references subscriptions,
  user_id uuid not null references profiles,
  checkin_id uuid references checkins,
  delta int not null,
  reason text not null check (reason in ('granted','used','expired','returned','adjusted')),
  created_at timestamptz not null default now()
);
create index on visit_ledger (subscription_id);

create table payouts (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references gyms,
  period date not null check (extract(day from period) = 1),
  visit_count int not null,
  total_fils bigint not null,
  status text not null default 'draft' check (status in ('draft','approved','paid')),
  statement_path text,
  created_at timestamptz not null default now(),
  unique (gym_id, period)
);

create table reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade,
  gym_id uuid not null references gyms,
  checkin_id uuid not null unique references checkins,
  rating int not null check (rating between 1 and 5),
  body text,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table trips (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade,
  emirate emirate not null,
  city text,
  starts_on date not null,
  ends_on date not null check (ends_on >= starts_on),
  created_at timestamptz not null default now()
);

create table favourites (
  user_id uuid not null references profiles on delete cascade,
  gym_id uuid not null references gyms on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, gym_id)
);

create table tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles,
  gym_id uuid references gyms,
  checkin_id uuid references checkins,
  kind text not null check (kind in ('support','refused_entry','gym_issue')),
  body text not null check (char_length(body) between 1 and 4000),
  status text not null default 'open' check (status in ('open','in_progress','closed')),
  created_at timestamptz not null default now()
);

create table consents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade,
  kind text not null check (kind in ('terms','privacy','waiver')),
  version text not null,
  created_at timestamptz not null default now(),
  unique (user_id, kind, version)
);

create table manual_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles,
  gym_id uuid not null references gyms,
  staff_id uuid not null references profiles,
  requested_at timestamptz not null,
  status text not null default 'waiting' check (status in ('waiting','confirmed','rejected','expired')),
  checkin_id uuid references checkins,
  created_at timestamptz not null default now()
);

create table notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade,
  channel text not null check (channel in ('push','email')),
  template text not null,
  data jsonb not null default '{}',
  sent_at timestamptz,
  created_at timestamptz not null default now()
);

create table fraud_flags (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references profiles,
  gym_id uuid references gyms,
  checkin_id uuid references checkins,
  kind text not null,
  detail jsonb not null default '{}',
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);

create table rate_limits (
  key text not null,
  window_start timestamptz not null,
  hits int not null default 0,
  primary key (key, window_start)
);

create table deletion_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles,
  due_at timestamptz not null,
  completed_at timestamptz,
  created_at timestamptz not null default now()
);

create table app_config (
  key text primary key,
  value jsonb not null,
  created_at timestamptz not null default now()
);
insert into app_config (key, value) values
  ('max_checkins_per_day', '1'),
  ('max_same_gym_per_30_days', '6'),
  ('token_ttl_seconds', '30'),
  ('pending_checkin_seconds', '90'),
  ('geofence_metres', '150'),
  ('device_change_cooldown_hours', '24'),
  ('manual_request_hours', '24'),
  ('consent_versions', '{"terms":"draft-1","privacy":"draft-1","waiver":"draft-1"}');

create table audit_log (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid,
  action text not null,
  entity text not null,
  entity_id text,
  before jsonb,
  after jsonb,
  created_at timestamptz not null default now()
);
create index on audit_log (created_at desc);
