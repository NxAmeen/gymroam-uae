# GymRoam UAE: Phase 1 plan

Status: draft for approval. No app code has been written.
Sources: the build prompt and the PRD doc "UAE Multi-Gym Pass App: PRD and Build Prompt".

## 1. What is being built

One subscription gives a member visits at partner gyms in all seven Emirates. The main user travels between Emirates for work, needs to find a gym fast and check in at reception.

| App | Platform | Users |
|---|---|---|
| member_app | iOS, Android | member |
| gym_scanner | phones, tablets | gym_staff, gym_manager |
| web_portal | Flutter web | platform_admin, gym_manager, company_admin |

Backend: Supabase (Auth, PostgreSQL + PostGIS, RLS, Edge Functions, Storage).

| Plan | AED incl. 5% VAT | Visits | Term | Renews |
|---|---|---|---|---|
| Trip Pass | 179 | 5 | 7 days | no |
| Roam 8 | 299 | 8 | 30 days | yes |
| Roam 16 | 549 | 16 | 30 days | yes |
| Corporate | custom | pooled | 12 months | per contract |

Standard gyms cost 1 visit (payout AED 20-30), premium 2 (up to AED 56). Payout is set per gym.

Rules, all server-side and configurable: 1 accepted check-in per member per Dubai day; 6 per gym per rolling 30 days; the listed reject reasons; visits expire at plan end; one 7-30 day freeze per year on monthly plans; cancel stops renewal; one active device with a change cooldown; 30-second single-use token; two-step redeem; no offline acceptance.

Targets: check-in API p95 < 1 s; gym search < 2 s on 4G. The PRD adds: cold start < 3 s, 99.9% monthly check-in availability, 50,000 members and 500 gyms without redesign, WCAG AA contrast, dynamic text, screen reader labels, daily backups with tested restore.

## 2. Conflicts and gaps found

| # | Issue | Proposed handling |
|---|---|---|
| C1 | Corporate is a launch plan with a company_admin role and portal area, but company accounts are "later". | Create tables and role. Seed Corporate as inactive. No company screens at launch. |
| C2 | Prompt says profile photo is required; PRD says required before first check-in. | Let sign-up finish without it; block purchase of a check-in token until a photo exists. |
| C3 | PRD says one account per verified phone, but email, Google and Apple sign-in are also offered. | Every member must verify a phone before buying. |
| C4 | "Capacity full" is a reject reason, but nobody checks out, so occupancy is unknown. | Capacity = maximum accepted pass check-ins per gym per clock hour. |
| C5 | PRD journey shows "crowd level" on the gym page. No data source exists; the prompt omits it. | Leave out. |
| C6 | Supabase's region list has no Middle East region. This affects PDPL cross-border transfer and latency. | Develop in ap-south-1 (Mumbai), pin Edge Functions to the database region, measure p95 from the UAE. A lawyer must confirm hosting before launch. |
| C7 | "Manual request" when data fails is undefined: acceptance, payout, daily limit, expiry. | See question Q3. |
| C8 | The 150 m check relies on location reported by the phone, which can be faked. | Treat it as one signal; keep photo confirmation and fraud flags. |

## 3. Questions

Needed before Phase 2:

- **Q1. Tooling.** This PC has Node, Git and Java, but no Flutter, Dart, Android SDK, Docker, Supabase CLI or Deno. May I install them? iOS builds need a Mac or a macOS CI runner: which do you have?
- **Q2. Capacity (C4).** Is an hourly check-in cap acceptable, or do gyms need something else?
- **Q3. Manual request (C7).** Proposed: staff file it, the member confirms within 24 hours, rules are checked as of the request time, then the visit is deducted and the payout recorded. Agreed?
- **Q4. Women-only.** Whole gym only, time slots only, or both? Are men-only slots needed? Proposed: both women-only forms, men-only supported by the same time-slot rule.
- **Q5. Corporate (C1).** Agreed to defer?

Needed before Phase 4 or later (defaults apply until answered):

- **Q6. Upgrade.** Default: charge the new plan in full now, new 30-day term, carry over unused visits to the end of that term. No proration.
- **Q7. Refunds.** Default: admin-initiated only, full or partial, no automatic rule. What is the published policy?
- **Q8. Gateway.** Telr, Network International, Checkout.com or Stripe? It must support recurring billing, Apple Pay and Google Pay.
- **Q9. Legal entity.** Name, mainland or free zone, TRN. Needed for invoices and the data-protection regime. Are gym payouts VAT-inclusive?
- **Q10. Providers.** Who supplies SMS OTP (UAE sender ID registration takes time) and transactional email?
- **Q11. Brand.** Final name and bundle IDs. Default: `ae.gymroam.member`, `ae.gymroam.scanner` as placeholders.

## 4. Assumptions

- "Visit" in the 6-per-gym rule means one check-in, not one visit unit.
- A rolling 30 days is the 30 x 24 hours before the request.
- A premium check-in with 1 visit left is rejected.
- Freeze "per year" means any rolling 365 days. A freeze blocks check-in and moves the renewal date.
- A failed renewal expires the plan at term end; no grace period.
- Device change cooldown: 24 hours, admin can reset. Pending check-in lifetime: 90 seconds.
- A member has at most one current subscription.
- Blackouts can be weekly recurring or one-off.
- "Favourites" and the Trips tab show the same saved gyms for now.
- Terms, waiver, privacy and refund texts are placeholders until a lawyer supplies them. Arabic needs a native-speaker review.
- All seed gyms are fictional.

## 5. Architecture

### Where the check-in logic lives

| Option | Trade-off |
|---|---|
| **A. SQL function in one transaction, called by a thin Edge Function (recommended)** | True row locks and one round trip. Rules are written in SQL and tested with SQL and concurrency tests. |
| B. TypeScript Edge Function with a direct Postgres connection | Easier unit tests, but more round trips while holding locks and connection pooling to manage. |
| C. Client calls a database RPC directly | Simplest, but loses token signing and rate limiting, and conflicts with the required Edge Functions. |

With A, the Edge Function verifies the token signature, identity and rate limit. The database decides accept or reject.

### Check-in sequence

1. Member app calls `issue_checkin_token` with device ID and, if allowed, location. It refreshes about every 25 seconds.
2. Scanner calls `redeem_checkin` (step `validate`). The token is marked used, every rule is checked, and a pending check-in returns name, photo URL (short-lived) and expiry, or a reason code.
3. Staff confirm the photo. `redeem_checkin` (step `confirm`) with an idempotency key locks the subscription, re-validates, deducts, records the payout and writes the ledger.
4. A push is queued after commit.

### Folder structure

```
gymroam-uae/
  apps/
    member_app/   gym_scanner/   web_portal/
      lib/features/<feature>/{data,domain,presentation}
  packages/
    core/            errors, result types, money, Dubai time, config
    design_system/   theme, components, state views
    localization/    ARB files (en, ar)
    domain_models/   shared freezed entities and enums
    supabase_client/ typed API clients
  supabase/
    migrations/  seed.sql  tests/
    functions/<name>/  functions/_shared/
  docs/
  .github/workflows/
  .env.example
```

Dart pub workspaces with Melos for scripts.

## 6. Database

All tables have `id uuid`, `created_at timestamptz` (UTC). Money is `bigint` fils.

### Requested tables

| Table | Main columns |
|---|---|
| profiles | user_id, role, full_name, phone (unique), dob (18+), gender, photo_path, emergency_name, emergency_phone, locale, deleted_at |
| devices | user_id, device_hash, platform, push_token, active, bound_at, revoked_at |
| gyms | name_en, name_ar, emirate, city, area, location geography(Point,4326), tier, visit_cost, payout_fils, women_only, amenities text[], status |
| gym_hours | gym_id, weekday, opens, closes |
| gym_rules | gym_id, kind (blackout, capacity, women_only, men_only), weekday, date, starts, ends, hourly_capacity |
| gym_staff | gym_id, user_id, role, active |
| plans | code, name_en, name_ar, price_fils, vat_rate_bp, visits, duration_days, auto_renew, freeze_allowed, active |
| subscriptions | user_id, plan_id, company_id, status, starts_at, ends_at, visits_total, visits_left, cancel_at_period_end, frozen_from, frozen_to, gateway_token_ref |
| payments | subscription_id, user_id, provider, gateway_ref (unique), amount_fils, vat_fils, status, refunded_fils |
| invoices | payment_id, number (sequential), net_fils, vat_fils, total_fils, trn, pdf_path |
| checkin_tokens | jti (unique), user_id, device_id, lat, lng, accuracy_m, expires_at, used_at |
| checkins | user_id, subscription_id, gym_id, staff_id, jti, status (pending, accepted, rejected, expired, reversed), reason, visit_cost, payout_fils, distance_m, staff_override, idempotency_key (unique), expires_at, accepted_at, dubai_day |
| payouts | gym_id, period, visit_count, total_fils, status, statement_path; unique (gym_id, period) |
| companies | name, trn, pooled_visits, seats, starts_at, ends_at |
| company_members | company_id, user_id, role, invite_status |
| reviews | user_id, gym_id, checkin_id, rating, body, status |
| trips | user_id, emirate, city, starts_on, ends_on |
| tickets | user_id, gym_id, checkin_id, kind, body, status |
| audit_log | actor_id, action, entity, entity_id, before, after; append-only |

### Added tables

| Table | Why |
|---|---|
| gym_photos | Gym detail gallery |
| favourites | Saved gyms |
| consents | Waiver, terms, privacy versions accepted |
| visit_ledger | Every visit added, deducted, expired or returned |
| subscription_freezes | Enforce the yearly limit |
| webhook_events | Webhook idempotency |
| app_config | Configurable limits |
| manual_requests | The no-data fallback |
| notifications | Push and email outbox |
| fraud_flags | Admin review |
| rate_limits | OTP and token limits |
| deletion_requests | PDPL deletion tracking |

A gym-partner (owner of several branches) table is not included: payouts are per gym. Say if one company will run several branches under one statement.

### Indexes

- GiST on `gyms.location`; btree on `gyms (emirate, status, tier)`; GIN on `gyms.amenities`.
- Partial unique: one accepted check-in per `(user_id, dubai_day)`. The limit is configurable, so if it is raised above 1 this index is dropped by migration; the function enforces the configured value.
- `checkins (user_id, gym_id, accepted_at)` and `(gym_id, accepted_at)`.
- Partial unique: one active device per user; one current subscription per user.

### RLS (enabled on every table; writes to money, visits and roles only through server functions)

| Data | member | gym_staff | gym_manager | company_admin | platform_admin |
|---|---|---|---|---|---|
| Own profile, device, consents | own | own | own | own | all |
| Gyms, hours, rules, photos | read active | read assigned | edit assigned (not tier, payout, status) | read active | all |
| gym_staff | none | own row | manage assigned gym | none | all |
| plans | read active | none | none | read active | all |
| subscriptions, payments, invoices | read own | none | none | own company | all |
| checkins | read own | assigned gym, today | assigned gym | none | all |
| payouts | none | none | read assigned | none | all |
| companies, company_members | own membership | none | none | own company | all |
| favourites, trips, tickets, reviews | own | create ticket for gym | gym's tickets | own | all |
| tokens, webhooks, rate_limits, config | none | none | none | none | config only |
| audit_log | none | none | none | none | read only |

Staff see a member's name and photo only through the `redeem_checkin` response.
Role is stored server-side and cannot be changed by its owner.

### Seed

4 plans; 21 fictional gyms (3 per Emirate) with mixed tiers, amenities, hours, women-only rules; test users for each role in local development only.

## 7. Edge Functions

| Function | Caller | Does |
|---|---|---|
| search_gyms | anyone signed in | Geo, text and filter search |
| create_checkout | member | Server price, starts payment |
| payment_webhook | provider | Verify signature, once only; activate or renew; invoice |
| issue_checkin_token | member | Signed 30 s token, rate limited |
| redeem_checkin | staff | Validate and confirm |
| manage_subscription | member, admin | Upgrade, freeze, cancel |
| run_payouts | schedule, admin | Monthly settlement |
| delete_account | member | Anonymise, keep legal records, within 30 days |

Scheduled jobs are also needed for expiry, renewal charges and notifications. Admin actions (refunds, onboarding) go through audited database functions.

## 8. Screen map

**member_app** (tabs: Home, Explore, Check-in centre button, Trips, Profile)

- Entry: splash, language, onboarding, sign-in, phone OTP, profile setup, waiver and terms
- Home: balance, plan status, nearby gyms, last visit
- Explore: list, map, search by city or area, filters, gym detail, directions
- Check-in: QR pass; states for no plan, expired, frozen, no visits, new device, no photo, offline
- Trips: saved gyms
- Profile: details, plans, checkout, subscription (upgrade, freeze, cancel), visit history, invoices, notifications, support, refused-entry report, settings (language, theme, device), delete account

**gym_scanner:** sign-in, gym picker, scanner, verification (photo, accept or reason, override confirmation), today's visits, manual request, report issue.

**web_portal**

- Gym manager: dashboard, profile, hours and blackouts, capacity, staff, visits, payout statements
- Platform admin: gym onboarding and approval, gyms, plans, members, payments, refunds, payouts, fraud flags, tickets, audit log
- Company admin: placeholder (see C1)

Every screen has loading, empty, error and offline states. Dark-first navy with lime accent, light theme, 48 px targets, mirrored layout in Arabic.

## 9. Packages (checked on pub.dev, 2026-12-04)

Latest stable is Flutter 3.50.1 with Dart 3.14.0. Flutter is not installed here.

| Package | Version | Note |
|---|---|---|
| flutter_riverpod | 3.5.0 | confirm web build in Phase 2 |
| go_router | 18.1.5 | |
| freezed / freezed_annotation | 4.0.3 / 3.1.0 | |
| json_serializable | 6.15.2 | |
| supabase_flutter | 2.18.3 | |
| google_maps_flutter | 2.20.1 | needs Flutter 3.47+ |
| geolocator | 14.1.2 | |
| mobile_scanner | 7.5.0 | |
| qr_flutter | 4.1.0 | last released May 2023. Proposed replacement: pretty_qr_code 3.6.0 (Jan 2026) |
| flutter_secure_storage | 11.2.0 | |
| firebase_messaging | 17.1.0 | |
| intl | 0.20.3 | may be pinned by the Flutter SDK |
| sentry_flutter | 10.7.0 | scrub personal data |
| screen_brightness | 2.1.12 | for the QR screen |
| google_sign_in / sign_in_with_apple | 7.2.0 / 8.2.0 | |

Versions are the latest published; whether they resolve together is unverified until the SDK is installed.

## 10. Phases

| Phase | Delivers | Needed from you |
|---|---|---|
| 2 Foundation | monorepo, theme, localisation, routing, schema, RLS and tests, seed, auth, profile, CI | Q1-Q5 |
| 3 Discovery | search, map, filters, detail, favourites, admin onboarding | Google Maps keys |
| 4 Money | plans, mock payments, webhook, subscriptions, invoices | Q6, Q7, Q9 |
| 5 Check-in | token, QR, scanner, redeem, anti-fraud, push | Firebase project, test devices |
| 6 Operations | manager portal, admin, payouts, support, deletion | |
| 7 Release | Arabic, accessibility, performance, security, gateway sandbox, store lists, docs | Q8, Q10, Q11, store accounts, legal texts |

Each phase ends with a demo, run instructions, test results and your approval.
