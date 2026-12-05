# Phase 4 Money Implementation Plan

> Executed natively in session.

**Goal:** buy, upgrade, renew, cancel and freeze a plan with a mock payment provider and VAT invoices.

## Global Constraints

- Money is integer fils; prices include 5% VAT and come from the server.
- Only a verified, once-only webhook event activates a plan. Clients cannot write billing tables.
- Billing SQL functions run only as `service_role`.
- Mock payments work only when `PAYMENT_PROVIDER=mock` and `ALLOW_MOCK_PAYMENTS=true`.
- No card data anywhere.

## Decisions

- Upgrade (a dearer plan while one is current): full price, new term, unused visits carried over.
- Refunds: admin only. A full refund ends the subscription; a partial one changes no visits.
- Failed renewal: the plan expires at term end.
- Invoice details (seller, buyer, description) are copied onto the invoice when issued; the seller is a marked placeholder. The PDF is drawn on the device from that record, in English.

## Review Focus

- The same webhook delivered twice, or two checkouts both paid.
- Wrong amount or bad signature.
- Failure after success for the same payment.
- Freeze used twice in a year, or outside 7-30 days.
- A renewal due while cancelled or frozen.

## Tasks

1. `0005_billing.sql` and `tests/billing.test.ts`.
2. `functions/_shared/payments.ts` (provider interface, mock), `create_checkout`, `payment_webhook`, `manage_subscription`; tests run the handlers against the database.
3. Models, `BillingRepository`, member screens: home balance, plans, checkout, subscription, invoices.
4. Verify.
