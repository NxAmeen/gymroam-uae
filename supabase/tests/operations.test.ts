import { randomUUID } from 'node:crypto';
import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { buyer, checkout, pay, row } from './billing_helpers';
import { as, freshDb } from './db';

let db: PGlite;
let gym: string;
let other: string;
let admin: string;
let manager: string;
let staff: string;
let member: string;

const gymId = async (name: string) => (await row(db, `select id from gyms where name_en=$1`, [name])).id as string;
const person = async (role?: string, at?: string) => {
  const id = await buyer(db);
  if (role === 'admin') await db.query(`update profiles set role='platform_admin' where user_id=$1`, [id]);
  else if (role) await db.query(`insert into gym_staff (gym_id,user_id,role) values ($1,$2,$3)`, [at, id, role]);
  return id;
};
/** An accepted visit on a given Dubai day. */
const visit = (user: string, day: string, at = gym, fils = 2200) =>
  db.query(`insert into checkins (user_id,gym_id,status,visit_cost,payout_fils,accepted_at,dubai_day)
    values ($1,$2,'accepted',1,$3,$4::date + time '08:00',$4)`, [user, at, fils, day]);
const run = async (who: string, sql: string, params: unknown[] = []) => (await as(db, who, sql, params)).rows;

beforeAll(async () => {
  db = await freshDb();
  gym = await gymId('Falcon Fitness Dubai');
  other = await gymId('Falcon Fitness Ajman');
  admin = await person('admin');
  manager = await person('manager', gym);
  staff = await person('staff', gym);
  member = await person();
  await pay(db, await checkout(db, member, 'roam_8'), 'evt-member');
  await visit(member, '2026-01-05');
  await visit(member, '2026-01-31');
  await visit(member, '2026-02-01');
  await visit(member, '2026-01-10', other, 3000);
});

describe('payouts', () => {
  it('totals a finished month per gym, and running again changes nothing', async () => {
    for (let i = 0; i < 2; i++) await run(admin, `select run_payouts('2026-01-01')`);
    const rows = await run(admin, `select gym_id, visit_count, total_fils::int total from payouts order by total`);
    expect(rows).toEqual([
      { gym_id: other, visit_count: 1, total: 3000 },
      { gym_id: gym, visit_count: 2, total: 4400 },
    ]);
  });

  it('refuses an unfinished month and non-admins', async () => {
    await expect(run(admin, `select run_payouts(date_trunc('month', now())::date)`)).rejects.toThrow('PERIOD_OPEN');
    await expect(run(manager, `select run_payouts('2026-01-01')`)).rejects.toThrow('ADMIN_ONLY');
  });

  it('shows a statement to that gym manager only', async () => {
    const { id } = await row(db, `select id from payouts where gym_id=$1`, [gym]);
    expect(await run(manager, `select * from payout_statement($1)`, [id])).toHaveLength(2);
    for (const who of [staff, member]) {
      await expect(run(who, `select * from payout_statement($1)`, [id])).rejects.toThrow('NOT_ALLOWED');
    }
  });

  it('moves draft to approved to paid, never back, and is not recalculated', async () => {
    const { id } = await row(db, `select id from payouts where gym_id=$1`, [gym]);
    const set = (status: string, who = admin) => run(who, `select set_payout_status($1,$2)`, [id, status]);
    await expect(set('paid')).rejects.toThrow('BAD_STATUS');
    await expect(set('approved', manager)).rejects.toThrow('ADMIN_ONLY');
    await set('approved');
    await visit(member, '2026-01-20');
    await run(admin, `select run_payouts('2026-01-01')`);
    expect((await row(db, `select visit_count n from payouts where id=$1`, [id])).n).toBe(2);
    await set('paid');
    await expect(set('approved')).rejects.toThrow('BAD_STATUS');
    expect((await row(db, `select count(*)::int n from audit_log where entity='payouts'`)).n).toBeGreaterThanOrEqual(2);
  });
});

describe('gym manager', () => {
  it('sees a summary of their own gym only', async () => {
    const [{ s }] = await run(manager, `select gym_summary($1) s`, [gym]);
    expect(s).toMatchObject({ today: 0 });
    await expect(run(manager, `select gym_summary($1)`, [other])).rejects.toThrow('NOT_ALLOWED');
    await expect(run(staff, `select gym_summary($1)`, [gym])).rejects.toThrow('NOT_ALLOWED');
  });

  it('lists visits without member names', async () => {
    const rows = await run(manager, `select * from gym_visits($1,'2026-01-01','2026-01-31')`, [gym]);
    expect(rows.length).toBeGreaterThanOrEqual(2);
    expect(Object.keys(rows[0]).sort()).toEqual(['at', 'payout_fils', 'reason', 'status', 'visit_cost']);
  });

  it('adds staff by phone and lists them', async () => {
    const hire = await buyer(db);
    const { phone } = await row(db, `select phone from profiles where user_id=$1`, [hire]);
    await run(manager, `select add_gym_staff($1,$2)`, [gym, phone]);
    expect((await run(manager, `select * from gym_staff_list($1)`, [gym])).map((r) => r.user_id)).toContain(hire);
    await expect(run(manager, `select add_gym_staff($1,$2)`, [other, phone])).rejects.toThrow('NOT_ALLOWED');
    await expect(run(manager, `select add_gym_staff($1,'+000')`, [gym])).rejects.toThrow('MEMBER_NOT_FOUND');
  });
});

describe('admin', () => {
  it('lists members and payments, and no one else can', async () => {
    const members = await run(admin, `select * from admin_members(null)`);
    expect(members.find((m) => m.user_id === member)).toMatchObject({ plan: 'Roam 8', visits_left: 8 });
    expect((await run(admin, `select * from admin_payments()`))[0]).toMatchObject({ full_name: 'Test Buyer' });
    for (const sql of [`select * from admin_members(null)`, `select * from admin_payments()`]) {
      await expect(run(manager, sql)).rejects.toThrow('ADMIN_ONLY');
    }
  });

  it('lets a member change phone again, and records it', async () => {
    await db.query(`insert into devices (user_id,device_hash) values ($1,'old')`, [member]);
    await run(admin, `select admin_reset_device($1)`, [member]);
    expect((await row(db, `select count(*)::int n from devices where user_id=$1 and active`, [member])).n).toBe(0);
    expect((await row(db, `select count(*)::int n from audit_log where action='RESET_DEVICE'`)).n).toBe(1);
  });
});

describe('support', () => {
  it('lets a member report a refused entry, visible to them, the gym manager and admins', async () => {
    await run(member, `insert into tickets (user_id,gym_id,kind,body) values ($1,$2,'refused_entry','Turned away')`, [member, gym]);
    for (const who of [member, manager, admin]) expect(await run(who, `select * from tickets`)).toHaveLength(1);
    expect(await run(staff, `select * from tickets`)).toHaveLength(0);
    await expect(
      run(member, `insert into tickets (user_id,kind,body) values ($1,'support','x')`, [randomUUID()]),
    ).rejects.toThrow();
  });
});

describe('account deletion', () => {
  it('removes personal data, ends the plan and keeps money and visit records', async () => {
    await db.query(`insert into favourites (user_id,gym_id) values ($1,$2)`, [member, gym]);
    const money = () => row(db, `select (select count(*) from payments where user_id=$1)::int p,
      (select count(*) from invoices)::int i, (select count(*) from checkins where user_id=$1)::int c`, [member]);
    const before = await money();
    await db.query(`select delete_account($1)`, [member]);
    expect(await money()).toEqual(before);
    expect(await row(db, `select full_name, phone, dob, gender, photo_path, emergency_name, emergency_phone,
      deleted_at is not null gone from profiles where user_id=$1`, [member])).toEqual({
      full_name: null, phone: null, dob: null, gender: null, photo_path: null, emergency_name: null,
      emergency_phone: null, gone: true,
    });
    expect((await row(db, `select status, gateway_token_ref t from subscriptions where user_id=$1`, [member])))
      .toEqual({ status: 'cancelled', t: null });
    expect((await row(db, `select count(*)::int n from favourites where user_id=$1`, [member])).n).toBe(0);
    expect((await row(db, `select body from tickets where user_id=$1`, [member])).body).toBe('[deleted]');
    expect((await row(db, `select completed_at is not null done from deletion_requests where user_id=$1`, [member])).done).toBe(true);
    await db.query(`select delete_account($1)`, [member]);
    expect((await row(db, `select count(*)::int n from deletion_requests where user_id=$1`, [member])).n).toBe(1);
  });

  it('cannot be called directly, and refuses the last admin', async () => {
    await expect(run(staff, `select delete_account($1)`, [staff])).rejects.toThrow(/permission denied/);
    await expect(db.query(`select delete_account($1)`, [admin])).rejects.toThrow('LAST_ADMIN');
  });
});
