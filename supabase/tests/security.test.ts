import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { createCheckout, Deps } from '../functions/_shared/billing';
import { MockProvider } from '../functions/_shared/payments';
import { buyer, row } from './billing_helpers';
import { as, freshDb } from './db';

let db: PGlite;
beforeAll(async () => {
  db = await freshDb();
});

const names = async (sql: string) => (await db.query<any>(sql)).rows.map((r) => r.n);

describe('database surface', () => {
  it('has row level security on every table', async () => {
    expect(
      await names(`select relname n from pg_class where relnamespace='public'::regnamespace
        and relkind='r' and not relrowsecurity and relname <> 'spatial_ref_sys'`),
    ).toEqual([]);
  });

  it('pins the search path of every privileged function', async () => {
    expect(
      await names(`select proname n from pg_proc where pronamespace='public'::regnamespace and prosecdef
        and coalesce(array_to_string(proconfig, ','), '') not like '%search_path=%'`),
    ).toEqual([]);
  });

  it('gives anonymous callers no function and no table', async () => {
    expect(
      await names(`select proname n from pg_proc where pronamespace='public'::regnamespace
        and has_function_privilege('anon', oid, 'execute')`),
    ).toEqual([]);
    expect(
      await names(`select relname n from pg_class where relnamespace='public'::regnamespace
        and relkind='r' and relname <> 'spatial_ref_sys' and has_table_privilege('anon', oid, 'select')`),
    ).toEqual([]);
  });
});

describe('a manager cannot use staff records to unmask members', () => {
  it('may only switch reception staff on and off', async () => {
    const gym = (await row(db, `select id from gyms limit 1`)).id;
    const manager = await buyer(db);
    const hire = await buyer(db);
    const stranger = await buyer(db);
    await db.query(
      `insert into gym_staff (gym_id,user_id,role) values ($1,$2,'manager'), ($1,$3,'staff')`,
      [gym, manager, hire],
    );
    await expect(
      as(db, manager, `insert into gym_staff (gym_id,user_id,role) values ($1,$2,'staff')`, [gym, stranger]),
    ).rejects.toThrow(/row-level security/);
    await expect(
      as(db, manager, `update gym_staff set user_id=$1 where user_id=$2`, [stranger, hire]),
    ).rejects.toThrow('ADMIN_ONLY');
    await as(db, manager, `update gym_staff set active=false where user_id=$1`, [hire]);
    expect((await row(db, `select active from gym_staff where user_id=$1`, [hire])).active).toBe(false);
  });
});

describe('checkout', () => {
  it('is rate limited per member', async () => {
    const user = await buyer(db);
    const deps: Deps = {
      provider: new MockProvider('s'),
      allowMockPayments: false,
      rpc: async (fn, args) => {
        const keys = Object.keys(args);
        const list = keys.map((k, i) => `${k} => $${i + 1}`).join(',');
        return (await db.query<any>(`select * from ${fn}(${list})`, keys.map((k) => args[k]))).rows;
      },
      payment: async () => undefined,
      isAdmin: async () => false,
    };
    const replies = [];
    for (let i = 0; i < 11; i++) replies.push(await createCheckout(user, { plan_code: 'roam_8' }, deps));
    expect(replies.slice(0, 10).every((r) => r.status === 200)).toBe(true);
    expect(replies[10].body.error).toBe('RATE_LIMITED');
  });
});

describe('identity fields', () => {
  const edit = (who: string, set: string) => as(db, who, `update profiles set ${set} where user_id = auth.uid()`);

  it('lets a member set gender and birth date once, and still edit the rest', async () => {
    const user = await buyer(db, 'profile');
    await edit(user, `gender='male', dob='1990-01-01'`);
    await expect(edit(user, `gender='female'`)).rejects.toThrow('LOCKED_FIELD');
    await expect(edit(user, `dob='1991-01-01'`)).rejects.toThrow('LOCKED_FIELD');
    await expect(edit(user, `gender=null`)).rejects.toThrow('LOCKED_FIELD');
    await edit(user, `gender='male', dob='1990-01-01', full_name='New Name'`);
  });

  it('lets only an admin correct them, and records it', async () => {
    const user = await buyer(db);
    const admin = await buyer(db);
    await db.query(`update profiles set role='platform_admin' where user_id=$1`, [admin]);
    const correct = (who: string) => as(db, who, `select admin_correct_identity($1,'female','1992-02-02')`, [user]);
    await expect(correct(user)).rejects.toThrow('ADMIN_ONLY');
    await correct(admin);
    expect((await row(db, `select gender, dob::text from profiles where user_id=$1`, [user])))
      .toEqual({ gender: 'female', dob: '1992-02-02' });
    expect((await row(db, `select count(*)::int n from audit_log where action='CORRECT_IDENTITY'`)).n).toBe(1);
  });
});
