import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { freshDb } from './db';
import { as } from './db';
import { buyer, checkout, pay, row } from './billing_helpers';

let db: PGlite;
beforeAll(async () => { db = await freshDb(); });

const sub = (user: string) => row(db,
  `select s.*, p.code from subscriptions s join plans p on p.id=s.plan_id
   where user_id=$1 and status in ('active','frozen')`, [user]);
const days = (a: Date, b: Date) => Math.round((+b - +a) / 86_400_000);
const ledger = async (user: string) =>
  (await db.query<any>(`select coalesce(sum(delta),0)::int n from visit_ledger where user_id=$1`, [user])).rows[0].n;

describe('who may run billing', () => {
  it('no billing function is open to app users', async () => {
    const open = await db.query<any>(`select p.proname from pg_proc p join pg_namespace n on n.oid=p.pronamespace
      where n.nspname='public' and p.prosecdef and has_function_privilege('anon', p.oid, 'execute')
      and p.prorettype <> 'trigger'::regtype`);
    expect(open.rows).toEqual([]);
    const user = await buyer(db);
    for (const call of [`create_checkout_payment('${user}','roam_8','mock')`,
      `apply_payment_event('mock','e','paid','r',1,null,'{}')`, `freeze_subscription('${user}',7)`,
      `set_auto_renew('${user}',false)`, `record_refund(gen_random_uuid(),1,'${user}')`, `run_subscription_maintenance()`]) {
      await expect(as(db, user, `select ${call}`), call).rejects.toThrow(/permission denied/);
    }
  });
});

describe('checkout', () => {
  it('takes the price from the plan and splits out VAT', async () => {
    const p = await checkout(db, await buyer(db), 'roam_8');
    expect([Number(p.amount_fils), Number(p.vat_fils)]).toEqual([29900, 1424]);
  });

  it('requires a verified phone, a complete profile and consents', async () => {
    for (const [missing, code] of [['phone', 'PHONE_REQUIRED'], ['profile', 'PROFILE_REQUIRED'], ['consents', 'CONSENT_REQUIRED']]) {
      await expect(checkout(db, await buyer(db, missing), 'roam_8')).rejects.toThrow(code);
    }
  });

  it('refuses inactive and quoted plans', async () => {
    await expect(checkout(db, await buyer(db), 'corporate')).rejects.toThrow('PLAN_UNAVAILABLE');
    await expect(checkout(db, await buyer(db), 'nope')).rejects.toThrow('PLAN_UNAVAILABLE');
  });
});

describe('payment events', () => {
  it('a pending checkout grants nothing until paid', async () => {
    const user = await buyer(db);
    await checkout(db, user, 'roam_8');
    expect(await sub(user)).toBeUndefined();
  });

  it('paid activates once, with an invoice, however often it is delivered', async () => {
    const user = await buyer(db);
    const p = await checkout(db, user, 'trip_pass');
    expect(await pay(db, p, 'evt-1')).toBe('activated');
    expect(await pay(db, p, 'evt-1')).toBe('duplicate');
    expect(await pay(db, p, 'evt-2')).toBe('ignored');
    const s = await sub(user);
    expect([s.visits_left, days(s.starts_at, s.ends_at), s.cancel_at_period_end]).toEqual([5, 7, false]);
    expect(await ledger(user)).toBe(5);
    const invoices = await db.query<any>(`select * from invoices where payment_id=$1`, [p.id]);
    expect(invoices.rows).toHaveLength(1);
    expect(Number(invoices.rows[0].net_fils) + Number(invoices.rows[0].vat_fils)).toBe(17900);
    expect(invoices.rows[0].seller.name).toMatch(/DRAFT/);
    expect(invoices.rows[0].buyer_name).toBe('Test Buyer');
    expect(invoices.rows[0].description).toBe('Trip Pass');
  });

  it('rejects a wrong amount and unknown payment without recording the event', async () => {
    const user = await buyer(db);
    const p = await checkout(db, user, 'roam_8');
    await expect(pay(db, p, 'evt-bad', { amount: 100 })).rejects.toThrow('AMOUNT_MISMATCH');
    await expect(pay(db, { ...p, gateway_ref: 'x' }, 'evt-x')).rejects.toThrow('UNKNOWN_PAYMENT');
    expect(await sub(user)).toBeUndefined();
    expect(await pay(db, p, 'evt-bad')).toBe('activated');
  });

  it('failed leaves no plan, and a late failure cannot undo success', async () => {
    const user = await buyer(db);
    const first = await checkout(db, user, 'roam_8');
    expect(await pay(db, first, 'f1', { type: 'failed' })).toBe('failed');
    expect(await sub(user)).toBeUndefined();
    const second = await checkout(db, user, 'roam_8');
    await pay(db, second, 'f2');
    expect(await pay(db, second, 'f3', { type: 'failed' })).toBe('ignored');
    expect((await sub(user)).status).toBe('active');
  });
});

describe('upgrade', () => {
  it('only to a dearer plan, carrying unused visits into a new term', async () => {
    const user = await buyer(db);
    await pay(db, await checkout(db, user, 'roam_8'), 'u1');
    await expect(checkout(db, user, 'roam_8')).rejects.toThrow('ALREADY_SUBSCRIBED');
    await expect(checkout(db, user, 'trip_pass')).rejects.toThrow('NOT_AN_UPGRADE');
    await pay(db, await checkout(db, user, 'roam_16'), 'u2');
    const s = await sub(user);
    expect([s.code, s.visits_left]).toEqual(['roam_16', 24]);
    expect(await ledger(user)).toBe(24);
  });

  it('two checkouts that are both paid never lose paid visits', async () => {
    const user = await buyer(db);
    const a = await checkout(db, user, 'roam_8');
    const b = await checkout(db, user, 'roam_8');
    await pay(db, a, 'd1');
    await pay(db, b, 'd2');
    expect((await sub(user)).visits_left).toBe(16);
  });
});

describe('cancel, renew and expire', () => {
  const nearlyOver = (user: string) =>
    db.query(`update subscriptions set ends_at = now() + interval '1 hour' where user_id=$1 and status='active'`, [user]);
  const due = async () =>
    (await db.query<any>(`select * from run_subscription_maintenance()`)).rows.map(r => r.user_id);

  it('renews an auto-renew plan: unused visits expire and the term extends', async () => {
    const user = await buyer(db);
    await pay(db, await checkout(db, user, 'roam_8'), 'r1', { token: 'tok_1' });
    await nearlyOver(user);
    expect(await due()).toContain(user);
    const before = await sub(user);
    const renewal = await row(db, `select * from create_renewal_payment($1,'mock')`, [before.id]);
    // A second run does not create a second charge.
    expect(await row(db, `select * from create_renewal_payment($1,'mock')`, [before.id])).toBeUndefined();
    expect(await pay(db, renewal, 'r2')).toBe('activated');
    const after = await sub(user);
    expect([after.id, after.visits_left, days(before.ends_at, after.ends_at)]).toEqual([before.id, 8, 30]);
    expect(await ledger(user)).toBe(8);
  });

  it('cancel stops the next renewal but keeps the term; resume restores it', async () => {
    const user = await buyer(db);
    await pay(db, await checkout(db, user, 'roam_8'), 'c1', { token: 'tok_2' });
    await db.query(`select set_auto_renew($1,false)`, [user]);
    await nearlyOver(user);
    expect(await due()).not.toContain(user);
    expect((await sub(user)).status).toBe('active');
    await db.query(`select set_auto_renew($1,true)`, [user]);
    expect(await due()).toContain(user);
  });

  it('expires at term end and zeroes unused visits', async () => {
    const user = await buyer(db);
    await pay(db, await checkout(db, user, 'trip_pass'), 'x1');
    await db.query(`update subscriptions set ends_at = now() - interval '1 second' where user_id=$1`, [user]);
    await db.query(`select * from run_subscription_maintenance()`);
    expect(await sub(user)).toBeUndefined();
    expect(await ledger(user)).toBe(0);
    await expect(db.query(`select set_auto_renew($1,true)`, [user])).rejects.toThrow('NO_ACTIVE_PLAN');
  });
});

describe('freeze', () => {
  const freeze = (user: string, n: number) => db.query(`select freeze_subscription($1,$2)`, [user, n]);

  it('is 7-30 days, once a year, on monthly plans, and extends the end', async () => {
    const user = await buyer(db);
    await pay(db, await checkout(db, user, 'roam_8'), 'z1');
    const before = await sub(user);
    for (const n of [6, 31]) await expect(freeze(user, n)).rejects.toThrow('FREEZE_LENGTH');
    await freeze(user, 10);
    const frozen = await sub(user);
    expect([frozen.status, days(before.ends_at, frozen.ends_at)]).toEqual(['frozen', 10]);
    await expect(checkout(db, user, 'roam_16')).rejects.toThrow('PLAN_FROZEN');
    await db.query(`update subscriptions set frozen_to = now() - interval '1 second' where id=$1`, [frozen.id]);
    await db.query(`select * from run_subscription_maintenance()`);
    expect((await sub(user)).status).toBe('active');
    await expect(freeze(user, 7)).rejects.toThrow('FREEZE_USED');
  });

  it('is refused on a trip pass', async () => {
    const user = await buyer(db);
    await pay(db, await checkout(db, user, 'trip_pass'), 'z2');
    await expect(freeze(user, 7)).rejects.toThrow('FREEZE_NOT_ALLOWED');
  });
});

describe('refunds', () => {
  it('partial keeps visits; the rest ends the plan; never more than paid; audited', async () => {
    const user = await buyer(db);
    const admin = await buyer(db);
    await db.query(`update profiles set role='platform_admin' where user_id=$1`, [admin]);
    const p = await checkout(db, user, 'roam_8');
    const refund = (n: number, by = admin) => db.query(`select record_refund($1,$2,$3)`, [p.id, n, by]);
    await expect(refund(100)).rejects.toThrow('NOT_REFUNDABLE');
    await pay(db, p, 'q1');
    await expect(refund(100, user)).rejects.toThrow('ADMIN_ONLY');
    await refund(1000);
    expect((await sub(user)).visits_left).toBe(8);
    await expect(refund(29000)).rejects.toThrow('REFUND_AMOUNT');
    await refund(28900);
    expect(await sub(user)).toBeUndefined();
    expect((await row(db, `select status from payments where id=$1`, [p.id])).status).toBe('refunded');
    expect((await db.query(`select 1 from audit_log where actor_id=$1 and action='REFUND'`, [admin])).rows).toHaveLength(2);
  });
});
