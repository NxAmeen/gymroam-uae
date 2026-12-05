import { randomUUID } from 'node:crypto';
import { PGlite } from '@electric-sql/pglite';
import { beforeEach, describe, expect, it } from 'vitest';
import { buyer, checkout, pay, row } from './billing_helpers';
import { as, freshDb } from './db';

let db: PGlite;
let gym: string;
let premium: string;
let women: string;
let staff: string;

const call = async (sql: string, params: unknown[] = []) => (await row(db, `select ${sql} r`, params)).r;
const gymId = async (like: string) =>
  (await row(db, `select id from gyms where name_en like $1`, [like])).id as string;
const here = async (id: string) =>
  row(db, `select extensions.st_y(location::extensions.geometry) lat,
    extensions.st_x(location::extensions.geometry) lng from gyms where id=$1`, [id]);

async function assign(gymIds: string[]) {
  const id = randomUUID();
  await db.query(`insert into auth.users (id) values ($1)`, [id]);
  for (const g of gymIds) {
    await db.query(`insert into gym_staff (gym_id,user_id,role) values ($1,$2,'staff')`, [g, id]);
  }
  return id;
}

async function member(plan = 'roam_8', gender = 'male') {
  const id = await buyer(db);
  await db.query(`update profiles set photo_path = user_id::text || '/p.jpg', gender=$2 where user_id=$1`, [id, gender]);
  await pay(db, await checkout(db, id, plan), `evt_${id}`);
  return id;
}

const issue = async (user: string, at: string | null = gym, device = 'dev-a') => {
  const p = at ? await here(at) : { lat: null, lng: null };
  return call(`issue_checkin_token($1,$2,'android',$3,$4,10)`, [user, device, p.lat, p.lng]);
};
const scan = (jti: string, g = gym, by = staff) => call(`scan_checkin($1,$2,$3)`, [jti, by, g]);
const confirm = (id: string, key = randomUUID(), override = false, by = staff) =>
  call(`confirm_checkin($1,$2,$3,$4)`, [id, by, key, override]);
async function visit(user: string, g = gym) {
  const s = await scan((await issue(user, g)).jti, g);
  return s.result === 'pending' ? confirm(s.checkin_id) : s;
}
const left = async (user: string) =>
  (await row(db, `select visits_left from subscriptions where user_id=$1`, [user])).visits_left;
/** Moves a member's past visits back so day and rolling limits can be exercised. */
const age = (user: string, days: number) =>
  db.query(`update checkins set accepted_at = accepted_at - make_interval(days => $2),
    dubai_day = dubai_day - $2 where user_id=$1 and status='accepted'`, [user, days]);

beforeEach(async () => {
  db = await freshDb();
  gym = await gymId('Falcon Fitness Dubai');
  premium = await gymId('Dune Performance Club Dubai');
  women = await gymId('Pearl Women Studio Dubai');
  staff = await assign([gym, premium, women]);
});

describe('accepted check-in', () => {
  it('shows the member, then deducts, records payout and queues a push', async () => {
    const user = await member();
    const s = await scan((await issue(user)).jti);
    expect(s).toMatchObject({ result: 'pending', name: 'Test Buyer', photo_path: `${user}/p.jpg`, needs_override: false });
    expect(await left(user)).toBe(8);
    expect(await confirm(s.checkin_id)).toMatchObject({ result: 'accepted', visits_left: 7 });
    expect(await row(db, `select status,visit_cost,payout_fils::int p from checkins`)).toEqual(
      { status: 'accepted', visit_cost: 1, p: 2200 });
    expect((await row(db, `select delta from visit_ledger where reason='used'`)).delta).toBe(-1);
    expect((await row(db, `select count(*)::int n from notifications where template='checkin_accepted'`)).n).toBe(1);
  });

  it('charges a premium gym two visits', async () => {
    const user = await member();
    expect(await visit(user, premium)).toMatchObject({ visits_left: 6 });
  });

  it('counts a repeated confirm once', async () => {
    const user = await member();
    const s = await scan((await issue(user)).jti);
    const key = randomUUID();
    await confirm(s.checkin_id, key);
    expect(await confirm(s.checkin_id, key)).toMatchObject({ result: 'accepted', visits_left: 7 });
    await expect(confirm(s.checkin_id)).rejects.toThrow('ALREADY_DECIDED');
    expect(await left(user)).toBe(7);
  });

  it('accepts only one of two pending redemptions', async () => {
    const user = await member();
    const a = await scan((await issue(user)).jti);
    const b = await scan((await issue(user, premium)).jti, premium);
    expect((await confirm(a.checkin_id)).result).toBe('accepted');
    expect(await confirm(b.checkin_id)).toMatchObject({ result: 'rejected', reason: 'DAILY_LIMIT' });
    expect(await left(user)).toBe(7);
  });
});

describe('rejections', () => {
  const rejected = (reason: string) => ({ result: 'rejected', reason });

  it('rejects a used, expired or unknown token', async () => {
    const user = await member();
    const { jti } = await issue(user);
    await scan(jti);
    const again = await scan(jti);
    expect(again).toMatchObject(rejected('TOKEN_USED'));
    expect(again.name).toBeUndefined();
    const other = await issue(user);
    await db.query(`update checkin_tokens set expires_at = now() - interval '1 second' where jti=$1`, [other.jti]);
    expect(await scan(other.jti)).toMatchObject(rejected('TOKEN_EXPIRED'));
    await expect(scan(randomUUID())).rejects.toThrow('TOKEN_INVALID');
    expect((await row(db, `select count(*)::int n from fraud_flags where kind='token_reused'`)).n).toBe(1);
  });

  it('rejects staff who are not assigned to the gym', async () => {
    const user = await member();
    const outsider = await assign([premium]);
    await expect(scan((await issue(user)).jti, gym, outsider)).rejects.toThrow('STAFF_NOT_ASSIGNED');
  });

  it('applies the daily limit', async () => {
    const user = await member();
    await visit(user);
    expect(await visit(user, premium)).toMatchObject(rejected('DAILY_LIMIT'));
  });

  it('allows six visits to one gym in 30 days', async () => {
    const user = await member('roam_16');
    for (let i = 0; i < 6; i++) {
      expect((await visit(user)).result).toBe('accepted');
      await age(user, 1);
    }
    expect(await visit(user)).toMatchObject(rejected('GYM_LIMIT'));
    await age(user, 31);
    expect((await visit(user)).result).toBe('accepted');
  });

  it.each([
    ['NOT_ENOUGH_VISITS', `update subscriptions set visits_left = 0 where user_id=$1`],
    ['NO_PLAN', `update subscriptions set ends_at = now() - interval '1 hour' where user_id=$1`],
    ['PLAN_FROZEN', `update subscriptions set status='frozen', frozen_to = now() + interval '7 days' where user_id=$1`],
  ])('rejects at the desk with %s', async (reason, change) => {
    const user = await member();
    const { jti } = await issue(user);
    await db.query(change, [user]);
    expect(await scan(jti)).toMatchObject(rejected(reason));
  });

  it.each([
    ['GYM_INACTIVE', `update gyms set status='suspended' where id=$1`],
    ['BLACKOUT', `insert into gym_rules (gym_id,kind) values ($1,'blackout')`],
    ['CAPACITY_FULL', `insert into gym_rules (gym_id,kind,hourly_capacity) values ($1,'capacity',0)`],
    ['WOMEN_ONLY', `insert into gym_rules (gym_id,kind) values ($1,'women_only')`],
  ])('rejects at the gym with %s', async (reason, change) => {
    const { jti } = await issue(await member());
    await db.query(change, [gym]);
    expect(await scan(jti)).toMatchObject(rejected(reason));
  });

  it('keeps a women-only gym for women', async () => {
    expect(await visit(await member(), women)).toMatchObject(rejected('WOMEN_ONLY'));
    expect((await visit(await member('roam_8', 'female'), women)).result).toBe('accepted');
  });

  it('rejects a phone more than 150 m away', async () => {
    const { jti } = await issue(await member(), premium);
    expect(await scan(jti)).toMatchObject(rejected('TOO_FAR'));
  });

  it('needs staff confirmation when there is no location', async () => {
    const user = await member();
    const s = await scan((await issue(user, null)).jti);
    expect(s.needs_override).toBe(true);
    await expect(confirm(s.checkin_id)).rejects.toThrow('OVERRIDE_REQUIRED');
    expect((await confirm(s.checkin_id, randomUUID(), true)).result).toBe('accepted');
  });

  it('expires an unconfirmed check-in and lets staff decline one', async () => {
    const user = await member();
    const a = await scan((await issue(user)).jti);
    await db.query(`update checkins set expires_at = now() - interval '1 second'`);
    expect(await confirm(a.checkin_id)).toMatchObject(rejected('PENDING_EXPIRED'));
    const b = await scan((await issue(user)).jti);
    await call(`decline_checkin($1,$2)`, [b.checkin_id, staff]);
    await expect(confirm(b.checkin_id)).rejects.toThrow('ALREADY_DECIDED');
    expect(await left(user)).toBe(8);
  });
});

describe('devices and tokens', () => {
  it('needs a photo and a plan', async () => {
    const user = await member();
    await db.query(`update profiles set photo_path = null where user_id=$1`, [user]);
    await expect(issue(user)).rejects.toThrow('PHOTO_REQUIRED');
    await expect(issue(await buyer(db))).rejects.toThrow(/PHOTO_REQUIRED|NO_PLAN/);
  });

  it('allows one phone, and a change only after the cooldown', async () => {
    const user = await member();
    await issue(user);
    await expect(issue(user, gym, 'dev-b')).rejects.toThrow('WRONG_DEVICE');
    await expect(call(`bind_device($1,'dev-b','ios')`, [user])).rejects.toThrow('DEVICE_COOLDOWN');
    const old = await issue(user);
    await db.query(`update devices set bound_at = now() - interval '25 hours'`);
    await call(`bind_device($1,'dev-b','ios')`, [user]);
    expect((await issue(user, gym, 'dev-b')).jti).toBeTruthy();
    expect(await scan(old.jti)).toMatchObject({ result: 'rejected', reason: 'WRONG_DEVICE' });
  });

  it('rate limits token requests', async () => {
    const user = await member();
    for (let i = 0; i < 10; i++) await issue(user);
    await expect(issue(user)).rejects.toThrow('RATE_LIMITED');
  });
});

describe('manual request', () => {
  const file = async (user: string) => {
    const { phone } = await row(db, `select phone from profiles where user_id=$1`, [user]);
    return call(`create_manual_request($1,$2,$3)`, [staff, gym, phone]);
  };
  const answer = (user: string, id: string, yes = true) =>
    call(`respond_manual_request($1,$2,$3)`, [user, id, yes]);

  it('deducts only after the member confirms, once', async () => {
    const user = await member();
    const { request_id } = await file(user);
    expect(await left(user)).toBe(8);
    await expect(answer(await member(), request_id)).rejects.toThrow('UNKNOWN_REQUEST');
    expect((await answer(user, request_id)).result).toBe('accepted');
    await expect(answer(user, request_id)).rejects.toThrow('ALREADY_DECIDED');
    expect(await left(user)).toBe(7);
  });

  it('lapses after 24 hours and can be refused', async () => {
    const user = await member();
    const a = await file(user);
    await db.query(`update manual_requests set requested_at = now() - interval '25 hours'`);
    expect(await answer(user, a.request_id)).toMatchObject({ result: 'rejected', reason: 'REQUEST_EXPIRED' });
    const b = await file(user);
    expect((await answer(user, b.request_id, false)).result).toBe('rejected');
    expect(await left(user)).toBe(8);
  });
});

it('is closed to signed-in users calling the database directly', async () => {
  const user = await member();
  await expect(as(db, user, `select issue_checkin_token($1,'x','ios',null,null,null)`, [user])).rejects.toThrow(/permission denied/);
  await expect(as(db, staff, `select confirm_checkin($1,$2,$3,true)`, [user, staff, randomUUID()])).rejects.toThrow(/permission denied/);
});

it('hides what a gym is paid from members and staff', async () => {
  const user = await member();
  await visit(user);
  expect((await as(db, user, `select status from checkins`)).rows).toHaveLength(1);
  for (const who of [user, staff]) {
    await expect(as(db, who, `select payout_fils from checkins`)).rejects.toThrow(/permission denied/);
  }
});
