import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { createCheckout, manageSubscription, paymentWebhook, type Deps } from '../functions/_shared/billing';
import { MockProvider } from '../functions/_shared/payments';
import { buyer, row } from './billing_helpers';
import { freshDb } from './db';

let db: PGlite;
let deps: Deps;
const provider = new MockProvider('test-secret');

beforeAll(async () => {
  db = await freshDb();
  deps = {
    provider,
    allowMockPayments: true,
    rpc: async (name, args) => {
      const keys = Object.keys(args);
      const call = keys.map((k, i) => `${k} => $${i + 1}`).join(', ');
      const values = keys.map((k) => (k === 'p_payload' ? JSON.stringify(args[k]) : args[k]));
      return (await db.query<any>(`select * from ${name}(${call})`, values)).rows;
    },
    payment: async (id) => row(db, `select * from payments where id=$1`, [id]),
    isAdmin: async (user) => !!(await row(db, `select 1 from profiles where user_id=$1 and role='platform_admin'`, [user])),
  };
});

const current = (user: string) =>
  row(db, `select * from subscriptions where user_id=$1 and status in ('active','frozen')`, [user]);

async function buy(user: string, plan: string, success = true) {
  const checkout = await createCheckout(user, { plan_code: plan }, deps);
  expect(checkout.status).toBe(200);
  const paid = await manageSubscription(user, { action: 'mock_pay', payment_id: checkout.body.payment_id, success }, deps);
  expect(paid.status).toBe(200);
  return checkout.body.payment_id as string;
}

describe('purchase', () => {
  it('goes from checkout to an active plan only through a signed event', async () => {
    const user = await buyer(db);
    const checkout = await createCheckout(user, { plan_code: 'roam_8', amount_fils: 1 }, deps);
    expect(checkout.body).toMatchObject({ amount_fils: 29900 });
    expect(checkout.body.checkout_url).toMatch(/^mock:/);
    expect(await current(user)).toBeUndefined();
    await manageSubscription(user, { action: 'mock_pay', payment_id: checkout.body.payment_id, success: true }, deps);
    expect((await current(user)).visits_left).toBe(8);
  });

  it('a declined payment activates nothing', async () => {
    const user = await buyer(db);
    await buy(user, 'roam_8', false);
    expect(await current(user)).toBeUndefined();
  });

  it('reports rule failures as codes', async () => {
    const result = await createCheckout(await buyer(db, 'phone'), { plan_code: 'roam_8' }, deps);
    expect(result).toEqual({ status: 400, body: { error: 'PHONE_REQUIRED' } });
    expect((await createCheckout('x', {}, deps)).status).toBe(400);
  });
});

describe('webhook', () => {
  const event = { id: 'w1', type: 'paid', gateway_ref: 'none', amount_fils: 1 };

  it('rejects missing, forged, altered and stale signatures', async () => {
    const good = await provider.sign(event);
    const forged = await new MockProvider('other').sign(event);
    const stale = await provider.sign(event, Date.now() - 10 * 60_000);
    for (const [body, signature] of [
      [good.body, null], [forged.body, forged.signature],
      [good.body.replace('1', '2'), good.signature], [stale.body, stale.signature],
    ] as const) {
      expect((await paymentWebhook(body, signature, deps)).status).toBe(401);
    }
  });

  it('answers a repeated delivery with success and changes nothing', async () => {
    const user = await buyer(db);
    const checkout = await createCheckout(user, { plan_code: 'trip_pass' }, deps);
    const payment = await deps.payment(checkout.body.payment_id as string);
    const signed = await provider.sign({ id: 'w2', type: 'paid', gateway_ref: payment.gateway_ref, amount_fils: 17900 });
    expect((await paymentWebhook(signed.body, signed.signature, deps)).body).toEqual({ result: 'activated' });
    expect(await paymentWebhook(signed.body, signed.signature, deps)).toEqual({ status: 200, body: { result: 'duplicate' } });
    expect((await current(user)).visits_left).toBe(5);
  });
});

describe('manage', () => {
  it('cancels, resumes and freezes for the signed-in member only', async () => {
    const user = await buyer(db);
    await buy(user, 'roam_8');
    await manageSubscription(user, { action: 'cancel' }, deps);
    expect((await current(user)).cancel_at_period_end).toBe(true);
    await manageSubscription(user, { action: 'resume' }, deps);
    await manageSubscription(user, { action: 'freeze', days: 7 }, deps);
    expect((await current(user)).status).toBe('frozen');
    expect((await manageSubscription(await buyer(db), { action: 'cancel' }, deps)).body).toEqual({ error: 'NO_ACTIVE_PLAN' });
    expect((await manageSubscription(user, { action: 'nonsense' }, deps)).status).toBe(400);
  });

  it("will not mock-pay another member's checkout, or when mock payments are off", async () => {
    const user = await buyer(db);
    const { body } = await createCheckout(user, { plan_code: 'roam_8' }, deps);
    const pay = { action: 'mock_pay', payment_id: body.payment_id, success: true };
    expect((await manageSubscription(await buyer(db), pay, deps)).status).toBe(404);
    expect((await manageSubscription(user, pay, { ...deps, allowMockPayments: false })).status).toBe(403);
    expect(await current(user)).toBeUndefined();
  });

  it('refunds only for an admin', async () => {
    const user = await buyer(db);
    const admin = await buyer(db);
    const payment = await buy(user, 'roam_8');
    const refund = { action: 'refund', payment_id: payment, amount_fils: 29900 };
    expect((await manageSubscription(user, refund, deps)).status).toBe(403);
    await db.query(`update profiles set role='platform_admin' where user_id=$1`, [admin]);
    expect((await manageSubscription(admin, refund, deps)).status).toBe(200);
    expect(await current(user)).toBeUndefined();
  });

  it('charges renewals that are due', async () => {
    const user = await buyer(db);
    await buy(user, 'roam_16');
    await db.query(`update subscriptions set ends_at = now() + interval '1 hour' where user_id=$1`, [user]);
    const { runRenewals } = await import('../functions/_shared/billing');
    expect((await runRenewals(deps)).body.charged).toBeGreaterThanOrEqual(1);
    const after = await current(user);
    expect(+after.ends_at - Date.now()).toBeGreaterThan(29 * 86_400_000);
  });
});
