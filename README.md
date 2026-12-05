# GymRoam UAE (working name)

| Path | What it is |
|---|---|
| `apps/member_app` | Member app (iOS, Android) |
| `apps/gym_scanner` | Reception app |
| `apps/web_portal` | Admin, gym manager and company web portal |
| `packages/` | Shared code |
| `supabase/` | Migrations, seed, database tests |
| `docs/superpowers/` | Phase 1 plan and build plans |

## Needs

Flutter 3.50.1, Node 24+. A local backend needs Docker. Android builds need the
Android SDK; iOS builds need a Mac.

## Test

```
flutter pub get
flutter analyze
npm ci
npm run test:db
```

Run `flutter test` inside each folder under `packages/` and `apps/` that has `test/`.

Database tests run on PGlite with PostGIS and a stand-in for Supabase's `auth`
and `storage` schemas. CI also applies the migrations to a real Supabase stack.

## Run (needs Docker)

```
npx supabase start
npx supabase db reset
```

Copy `.env.example` to `.env` and fill in the URL and publishable key printed by
`npx supabase status`. Then, from an app folder:

```
flutter run --dart-define-from-file=../../.env
```

Test users for each role: set `SUPABASE_SERVICE_ROLE_KEY` and `DEV_PASSWORD`,
then `npm run seed:dev-users`. Local test phone: +971500000001, code 123456.
An Android emulator reaches your computer at `10.0.2.2`, not `127.0.0.1`; local
`http` also needs cleartext traffic allowed in a debug build.

## Maps

Without a key the gym list works and the map says it is not set up. To turn it
on, set the `MAPS_API_KEY` environment variable for the native build (on iOS,
add it as a build setting) and pass `--dart-define=MAPS_ENABLED=true`. Restrict
the key to the app's package name and bundle ID.

## Payments (mock only)

Copy `supabase/functions/.env.example` to `supabase/functions/.env`, set a random
`PAYMENT_WEBHOOK_SECRET` and `ALLOW_MOCK_PAYMENTS=true` (development only), then:

```
npx supabase functions serve --env-file supabase/functions/.env
```

Renewals and expiry need a scheduled POST to `manage_subscription` with
`{"action":"run_renewals"}` and the `x-cron-secret` header, at least hourly. It is
not scheduled yet. Before launch, set the company details in `app_config` key
`invoice_seller`.

## After changing models or strings

```
cd packages/domain_models && dart run build_runner build
cd packages/localization && flutter gen-l10n
```

## Not set up yet

- Google and Apple sign-in need client IDs and secrets in the Supabase project.
- SMS delivery needs a provider.
- Terms, privacy and waiver texts are placeholders for a lawyer to replace.

## Check-in

Set `CHECKIN_TOKEN_SECRET` (a long random string) in `supabase/functions/.env` before serving the functions.
`issue_checkin_token` is the member side (QR pass, phone binding, manual-request answers);
`redeem_checkin` is reception. All rules are in `supabase/migrations/20261205000006_checkin.sql`.

Gym staff are linked in the `gym_staff` table. Push messages are queued in `notifications` but not
sent yet: sending needs a Firebase project.

## Operations

- Admins and gym managers use `web_portal`. Create the first admin by setting `profiles.role = 'platform_admin'` in SQL.
- Payouts: admins calculate a finished month in the portal. To schedule it, call `run_payouts` monthly with the
  `x-cron-secret` header. Approved statements are never recalculated. Paying gyms happens outside the app.
- Account deletion: `delete_account` erases personal data at once and keeps payment, invoice and visit records.
  A lawyer must confirm what has to be kept and for how long.

## Release

See `docs/deploy.md`, `docs/store-checklist.md` and `docs/security-review.md`.
