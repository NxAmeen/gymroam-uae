# Security review, 5 December 2026

A review of the code by its author, with automated tests. It is not an independent audit or a penetration
test, and it did not run against a hosted project.

## Checked by tests (`supabase/tests/security.test.ts` and others)

- Row level security is on for every table.
- Anonymous callers can run no function and read no table.
- Every privileged function pins its search path.
- Gym payout rates and saved card references are not readable by app users.
- Check-in and money functions are server only.

## Fixed in this review

- A gym manager could add any user ID as staff and so read that person's name and phone.
- Checkout had no rate limit (now 10 per member per 10 minutes).

## Open, to decide before launch

1. **Fixed:** gender and date of birth are set once; only an admin can correct them (audited). The first value is
   still self-declared and not verified against any document.
2. **The profile photo can be changed at any time.** Someone could swap in a friend's photo on their own
   phone. Option: lock it, or review changes.
3. **Managers add staff by phone number without that person's consent**, which reveals the name behind a
   number (limited to 20 an hour). Option: an invitation the person accepts.
4. **A deleted account's existing session lasts until its token expires** (up to an hour) and could still
   write profile fields, favourites or tickets.
5. Phone location can be faked; photo confirmation and fraud flags are the other defences.
6. OTP rate limits depend on Supabase Auth settings.
7. Admins have no multi-factor sign-in.
8. `npm audit` reports no known vulnerabilities in the test tooling. Dart and Deno dependencies are not audited.

## Performance

Database time only, in memory on a development PC with 504 gyms and 40 members, no network:
search p95 about 10 ms, a full check-in (issue, scan, confirm) p95 about 6 ms. This says nothing yet about
the targets of under 1 s for check-in and 2 s for search on 4G, which need a hosted project and phones.
