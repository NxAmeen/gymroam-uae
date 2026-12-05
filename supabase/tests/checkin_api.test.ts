import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { CheckinDeps, issueToken, redeem } from '../functions/_shared/checkin';
import { signToken, verifyToken } from '../functions/_shared/token';
import { buyer, checkout, pay, row } from './billing_helpers';
import { freshDb } from './db';

const secret = 'test-secret';
let db: PGlite;
let deps: CheckinDeps;
let user: string;
let staff: string;
let gym: string;

beforeAll(async () => {
  db = await freshDb();
  gym = (await row(db, `select id from gyms where name_en='Falcon Fitness Dubai'`)).id;
  staff = await buyer(db);
  await db.query(`insert into gym_staff (gym_id,user_id,role) values ($1,$2,'staff')`, [gym, staff]);
  user = await buyer(db);
  await db.query(`update profiles set photo_path = user_id::text || '/p.jpg' where user_id=$1`, [user]);
  await pay(db, await checkout(db, user, 'roam_8'), 'evt');
  deps = {
    secret,
    async call(fn, args) {
      const names = Object.keys(args);
      const list = names.map((n, i) => `${n} => $${i + 1}`).join(',');
      return (await row(db, `select ${fn}(${list}) r`, names.map((n) => args[n]))).r;
    },
    photoUrl: async (path) => `https://signed.example/${path}`,
  };
});

describe('token signing', () => {
  it('round-trips and rejects tampering', async () => {
    const jti = crypto.randomUUID();
    const token = await signToken(jti, 'user', secret);
    expect(await verifyToken(token, secret)).toBe(jti);
    expect(await verifyToken(token, 'other')).toBeNull();
    expect(await verifyToken(token.replace(jti, crypto.randomUUID()), secret)).toBeNull();
    expect(await verifyToken('rubbish', secret)).toBeNull();
  });
});

describe('member and desk requests', () => {
  const device = '0b6f6a4e-0000-4000-8000-000000000001';

  it('runs a check-in from QR to deduction', async () => {
    const issued = await issueToken(user, { device_id: device, platform: 'ios' }, deps);
    expect(issued.status).toBe(200);
    const scanned = await redeem(staff, { step: 'validate', gym_id: gym, token: issued.body.token }, deps);
    expect(scanned.body).toMatchObject({ result: 'pending', name: 'Test Buyer', needs_override: true });
    expect(scanned.body.photo_url).toContain('https://signed.example/');
    expect(scanned.body.photo_path).toBeUndefined();
    const done = await redeem(staff, {
      step: 'confirm', checkin_id: scanned.body.checkin_id, idempotency_key: crypto.randomUUID(), override: true,
    }, deps);
    expect(done.body).toMatchObject({ result: 'accepted', visits_left: 7 });
  });

  it('refuses bad input and unsigned tokens', async () => {
    expect((await issueToken(user, {}, deps)).body.error).toBe('INVALID_INPUT');
    expect((await redeem(staff, { step: 'validate', gym_id: gym, token: 'x' }, deps)).body.error).toBe('TOKEN_INVALID');
    expect((await redeem(staff, { step: 'nope' }, deps)).body.error).toBe('INVALID_INPUT');
  });

  it('passes rule errors through as codes', async () => {
    const other = await issueToken(user, { device_id: '0b6f6a4e-0000-4000-8000-000000000002', platform: 'ios' }, deps);
    expect(other).toMatchObject({ status: 400, body: { error: 'WRONG_DEVICE' } });
  });
});
