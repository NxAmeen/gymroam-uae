# Deployment guide

Written from the code. **None of these steps has been run against a hosted project yet**, so treat the
first deployment as a rehearsal on a staging project.

## 1. Decide first

- Hosting region. Supabase has no Middle East region; the plan was `ap-south-1`. A lawyer must confirm that
  personal data may be stored there.
- Payment gateway. Only the mock provider exists, so **real payments cannot be taken yet**.

## 2. Database and functions

```
npx supabase login
npx supabase link --project-ref <ref>
npx supabase db push
npx supabase functions deploy
```

Do **not** run `seed.sql` or `seed:dev-users` in production: the gyms are fictional. `db push` does not seed,
so plans must be created there too: copy the `insert into plans` statement from `supabase/seed.sql`.

Set the function secrets (long random values, never committed):

```
npx supabase secrets set PAYMENT_PROVIDER=<provider> PAYMENT_WEBHOOK_SECRET=<value> CRON_SECRET=<value> CHECKIN_TOKEN_SECRET=<value>
```

Leave `ALLOW_MOCK_PAYMENTS` unset. With `PAYMENT_PROVIDER=mock` and mock payments off, nobody can pay.

## 3. Project settings

- Auth: phone provider (SMS sender), email sender, Google and Apple client IDs, redirect URLs
  `ae.gymroam.member://login-callback`, `ae.gymroam.scanner://login-callback` and the portal address.
- Auth rate limits for OTP: review them; the app relies on Supabase for these.
- `app_config`: replace `invoice_seller` (company name, TRN) and `consent_versions` once real texts exist.
- Backups: daily, and rehearse one restore.

## 4. Schedules

| Job | How often | Request |
|---|---|---|
| Renewals and expiry | hourly | POST `manage_subscription`, body `{"action":"run_renewals"}`, headers `x-cron-secret` and `Authorization: Bearer <publishable key>` |
| Payout drafts | monthly, after the 1st (Dubai) | POST `run_payouts`, header `x-cron-secret` |

Push messages need no external scheduler: `db push` creates a `send-push` job (pg_cron) that runs every minute.
It does nothing until these two vault entries exist, so add them once per project in the SQL editor:

```sql
select vault.create_secret('https://<ref>.supabase.co', 'project_url');
select vault.create_secret('<the same value as CRON_SECRET>', 'cron_secret');
```

Push also needs the `FCM_SERVICE_ACCOUNT_JSON` function secret. A message that cannot be sent is dropped after
an hour. To stop sending: `select cron.unschedule('send-push');`

## 5. First administrator

Sign up in the portal, then in the SQL editor:

```sql
update profiles set role = 'platform_admin' where user_id = '<user id>';
```

## 6. Apps

Build with `--dart-define-from-file=.env.production` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`).

```
flutter build appbundle --dart-define-from-file=../../.env.production
flutter build ipa --dart-define-from-file=../../.env.production
flutter build web --dart-define-from-file=../../.env.production
```

Host `apps/web_portal/build/web` on any static host with HTTPS. For maps see the README.

## 7. After deploying

Check on real phones: sign-up, purchase, check-in at a desk, manual request, account deletion (and that the
deleted person can no longer sign in), a payout run. Measure check-in and search time from the UAE.
