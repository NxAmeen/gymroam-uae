import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { as, freshDb } from './db';

const id = (n: number) => `00000000-0000-0000-0000-${String(n).padStart(12, '0')}`;
const [member, other, staff, manager, company, admin] = [1, 2, 3, 4, 5, 6].map(id);

let db: PGlite;
let gym: string, otherGym: string, plan: string;

const one = async (sql: string, p: unknown[] = []) => (await db.query<any>(sql, p)).rows[0];
const count = async (user: string, table: string) =>
  (await as(db, user, `select count(*)::int n from ${table}`)).rows[0].n;
const changed = async (user: string, sql: string, p: unknown[] = []) =>
  (await as(db, user, sql, p)).affectedRows;

beforeAll(async () => {
  db = await freshDb();
  for (const u of [member, other, staff, manager, company, admin]) {
    await db.query(`insert into auth.users (id, email) values ($1, $2)`, [u, `${u}@test.local`]);
  }
  gym = (await one(`select id from gyms order by name_en limit 1`)).id;
  otherGym = (await one(`select id from gyms order by name_en desc limit 1`)).id;
  plan = (await one(`select id from plans where code='roam_8'`)).id;
  await db.query(`update profiles set role='platform_admin' where user_id=$1`, [admin]);
  await db.query(`update profiles set role='company_admin' where user_id=$1`, [company]);
  await db.query(`insert into gym_staff (gym_id,user_id,role) values ($1,$2,'staff'),($1,$3,'manager')`, [gym, staff, manager]);
  const co = (await one(`insert into companies (name) values ('Test Co') returning id`)).id;
  await db.query(`insert into companies (name) values ('Rival Co')`);
  await db.query(`insert into company_members (company_id,user_id,role,invite_status) values ($1,$2,'admin','accepted')`, [co, company]);
  for (const u of [member, other]) {
    const sub = (await one(`insert into subscriptions (user_id,plan_id,status,starts_at,ends_at,visits_total,visits_left)
      values ($1,$2,'active',now(),now()+interval '30 days',8,8) returning id`, [u, plan])).id;
    for (const g of [gym, otherGym]) {
      await db.query(`insert into checkins (user_id,subscription_id,gym_id,status) values ($1,$2,$3,'rejected')`, [u, sub, g]);
    }
  }
  await db.query(`insert into payouts (gym_id,period,visit_count,total_fils) values ($1,'2026-11-01',1,2000),($2,'2026-11-01',1,2000)`, [gym, otherGym]);
});

describe('profiles', () => {
  it('are created for new auth users as members', async () => {
    expect((await one(`select role from profiles where user_id=$1`, [member])).role).toBe('member');
  });
  it('copy the phone only once it is confirmed', async () => {
    await db.query(`update auth.users set phone='971500000001' where id=$1`, [member]);
    expect((await one(`select phone from profiles where user_id=$1`, [member])).phone).toBeNull();
    await db.query(`update auth.users set phone_confirmed_at=now() where id=$1`, [member]);
    expect((await one(`select phone from profiles where user_id=$1`, [member])).phone).toBe('971500000001');
  });
  it('are private to their owner', async () => {
    expect(await count(member, 'profiles')).toBe(1);
    expect(await count(staff, 'profiles')).toBe(1);
    expect(await changed(member, `update profiles set full_name='x' where user_id=$1`, [other])).toBe(0);
  });
  it('cannot have role or phone changed by the owner', async () => {
    await expect(as(db, member, `update profiles set role='platform_admin' where user_id=$1`, [member])).rejects.toThrow(/permission denied/);
    await expect(as(db, member, `update profiles set phone='1' where user_id=$1`, [member])).rejects.toThrow(/permission denied/);
  });
  it('accept exactly 18 and reject one day younger (Dubai date)', async () => {
    const set = (days: number) => as(db, member, `update profiles set dob =
      ((now() at time zone 'Asia/Dubai')::date - interval '18 years')::date + ${days} where user_id=$1`, [member]);
    await expect(set(0)).resolves.toBeDefined();
    await expect(set(1)).rejects.toThrow(/UNDERAGE/);
  });
});

describe('consents', () => {
  it('are recorded only for the current versions', async () => {
    const has = async () => (await as(db, member, `select has_current_consents() v`)).rows[0].v;
    expect(await has()).toBe(false);
    await expect(as(db, member, `select accept_consents('{"terms":"old","privacy":"old","waiver":"old"}')`)).rejects.toThrow(/STALE_CONSENT/);
    await as(db, member, `select accept_consents(current_consent_versions())`);
    expect(await has()).toBe(true);
    expect(await count(other, 'consents')).toBe(0);
  });
});

describe('member', () => {
  it('sees only own money and visit data', async () => {
    expect(await count(member, 'subscriptions')).toBe(1);
    expect(await count(member, 'checkins')).toBe(2);
    expect(await count(member, 'payouts')).toBe(0);
    expect(await count(member, 'audit_log')).toBe(0);
  });
  it('cannot write visits, subscriptions or plans', async () => {
    await expect(as(db, member, `update subscriptions set visits_left=99`)).rejects.toThrow(/permission denied/);
    await expect(as(db, member, `delete from checkins`)).rejects.toThrow(/permission denied/);
    expect(await changed(member, `update plans set price_fils=1`)).toBe(0);
  });
  it('cannot read server-only tables', async () => {
    for (const t of ['checkin_tokens', 'webhook_events', 'rate_limits']) {
      await expect(count(member, t), t).rejects.toThrow(/permission denied/);
    }
  });
  it('sees active gyms and plans only', async () => {
    expect(await count(member, 'gyms')).toBe(21);
    expect(await count(member, 'plans')).toBe(3);
  });
  it('manages own favourites and devices are read only', async () => {
    await as(db, member, `insert into favourites (user_id,gym_id) values ($1,$2)`, [member, gym]);
    await expect(as(db, member, `insert into favourites (user_id,gym_id) values ($1,$2)`, [other, gym])).rejects.toThrow(/row-level security/);
    await expect(as(db, member, `insert into devices (user_id,device_hash) values ($1,'x')`, [member])).rejects.toThrow(/permission denied/);
  });
  it('can only use own photo folder', async () => {
    const put = (who: string) => as(db, member, `insert into storage.objects (bucket_id,name) values ('profile-photos',$1)`, [`${who}/avatar.jpg`]);
    await expect(put(member)).resolves.toBeDefined();
    await expect(put(other)).rejects.toThrow(/row-level security/);
  });
});

describe('gym staff and manager', () => {
  it('see check-ins for their gym only', async () => {
    expect(await count(staff, 'checkins')).toBe(2);
    expect(await count(manager, 'checkins')).toBe(2);
    expect(await count(staff, 'subscriptions')).toBe(0);
  });
  it('payouts are for the manager of that gym only', async () => {
    expect(await count(staff, 'payouts')).toBe(0);
    expect(await count(manager, 'payouts')).toBe(1);
  });
  it('gym_staff rows set the profile role', async () => {
    expect((await one(`select role from profiles where user_id=$1`, [staff])).role).toBe('gym_staff');
    expect((await one(`select role from profiles where user_id=$1`, [manager])).role).toBe('gym_manager');
  });
  it('manager edits own gym but not tier, payout or status', async () => {
    expect(await changed(manager, `update gyms set area='New' where id=$1`, [gym])).toBe(1);
    expect(await changed(manager, `update gyms set area='New' where id=$1`, [otherGym])).toBe(0);
    for (const set of [`payout_fils=3000`, `status='suspended'`, `tier=case when tier='premium' then 'standard'::gym_tier else 'premium'::gym_tier end`]) {
      await expect(as(db, manager, `update gyms set ${set} where id=$1`, [gym])).rejects.toThrow(/ADMIN_ONLY/);
    }
    expect(await changed(staff, `update gyms set area='x' where id=$1`, [gym])).toBe(0);
  });
  it('manager adds staff but cannot create managers', async () => {
    await expect(as(db, manager, `insert into gym_staff (gym_id,user_id,role) values ($1,$2,'manager')`, [gym, other])).rejects.toThrow(/row-level security/);
    await expect(as(db, manager, `insert into gym_staff (gym_id,user_id,role) values ($1,$2,'staff')`, [otherGym, other])).rejects.toThrow(/row-level security/);
  });
});

describe('company and platform admin', () => {
  it('company admin sees own company only', async () => {
    expect(await count(company, 'companies')).toBe(1);
    expect(await count(company, 'company_members')).toBe(1);
    expect(await count(company, 'checkins')).toBe(0);
  });
  it('platform admin sees everything and every change is audited', async () => {
    expect(await count(admin, 'subscriptions')).toBe(2);
    expect(await changed(admin, `update plans set price_fils=18000 where code='trip_pass'`)).toBe(1);
    const log = (await as(db, admin, `select actor_id, action, entity from audit_log`)).rows;
    expect(log).toContainEqual({ actor_id: admin, action: 'UPDATE', entity: 'plans' });
    await expect(as(db, admin, `delete from audit_log`)).rejects.toThrow(/permission denied/);
  });
});
