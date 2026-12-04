import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { as, freshDb } from './db';

const member = '00000000-0000-0000-0000-000000000001';
const admin = '00000000-0000-0000-0000-000000000002';
let db: PGlite;

beforeAll(async () => {
  db = await freshDb();
  for (const u of [member, admin]) await db.query(`insert into auth.users (id) values ($1)`, [u]);
  await db.query(`update profiles set role='platform_admin' where user_id=$1`, [admin]);
});

const search = async (args = '') =>
  (await as(db, member, `select * from search_gyms(${args})`)).rows;

describe('payout privacy', () => {
  it('members cannot read what a gym is paid', async () => {
    await expect(as(db, member, `select payout_fils from gyms`)).rejects.toThrow(/permission denied/);
    await expect(as(db, member, `select * from admin_list_gyms()`)).rejects.toThrow(/ADMIN_ONLY/);
    expect(Object.keys((await search())[0])).not.toContain('payout_fils');
  });
});

describe('search_gyms', () => {
  it('returns every active gym by name when unfiltered', async () => {
    const r = await search();
    expect(r).toHaveLength(21);
    expect(r.map(g => g.name_en)).toEqual([...r.map(g => g.name_en)].sort());
    expect(r[0].distance_m).toBeNull();
  });

  it('filters by emirate, tier, amenities and women', async () => {
    expect(await search(`p_emirate => 'ajman'`)).toHaveLength(3);
    expect(await search(`p_tier => 'premium'`)).toHaveLength(7);
    expect(await search(`p_amenities => array['pool','sauna']`)).toHaveLength(7);
    expect(await search(`p_women_only => true`)).toHaveLength(7);
  });

  it('includes gyms with women-only hours in the women filter', async () => {
    await db.query(`insert into gym_rules (gym_id, kind, weekday, starts, ends)
      select id, 'women_only', 1, '10:00', '12:00' from gyms where name_en = 'Falcon Fitness Ajman'`);
    expect(await search(`p_women_only => true`)).toHaveLength(8);
  });

  it('searches English and Arabic names and areas, treating wildcards as text', async () => {
    expect((await search(`p_query => 'business bay'`)).map(g => g.area)).toEqual(['Business Bay']);
    expect(await search(`p_query => 'عجمان'`)).toHaveLength(3);
    expect(await search(`p_query => '%'`)).toHaveLength(0);
    expect(await search(`p_query => '_'`)).toHaveLength(0);
    expect(await search(`p_query => '   '`)).toHaveLength(21);
  });

  it('sorts by distance and respects the radius', async () => {
    const r = await search(`p_lat => 25.2048, p_lng => 55.2708, p_radius_m => 5000`);
    expect(r).toHaveLength(3);
    expect(r[0].emirate).toBe('dubai');
    expect(r[0].distance_m).toBeLessThan(r[2].distance_m);
    expect(await search(`p_lat => 23.0, p_lng => 52.0, p_radius_m => 1000`)).toHaveLength(0);
  });

  it('hides gyms that are not approved', async () => {
    await db.query(`update gyms set status='pending' where name_en='Falcon Fitness Dubai'`);
    expect(await search(`p_emirate => 'dubai'`)).toHaveLength(2);
    expect(await as(db, admin, `select * from search_gyms()`).then(r => r.rows)).toHaveLength(20);
    await db.query(`update gyms set status='active'`);
  });
});

describe('gym_is_open (Dubai time)', () => {
  const open = async (utc: string) =>
    (await db.query<any>(`select gym_is_open((select id from gyms where name_en='Falcon Fitness Dubai'), $1) v`, [utc])).rows[0].v;

  it('uses Dubai time', async () => {
    // Seeded hours are 06:00-23:00; Dubai is UTC+4.
    expect(await open('2026-12-07T01:59:00Z')).toBe(false);
    expect(await open('2026-12-07T02:00:00Z')).toBe(true);
    expect(await open('2026-12-07T19:00:00Z')).toBe(false);
  });

  it('handles hours that cross midnight and round the clock', async () => {
    const id = `(select id from gyms where name_en='Falcon Fitness Dubai')`;
    await db.exec(`delete from gym_hours where gym_id=${id};
      insert into gym_hours (gym_id,weekday,opens,closes) select ${id}, 1, '18:00', '02:00'`);
    expect(await open('2026-12-07T21:00:00Z')).toBe(true);   // Tue 01:00, from Monday's shift
    expect(await open('2026-12-07T22:30:00Z')).toBe(false);  // Tue 02:30
    expect(await open('2026-12-06T21:00:00Z')).toBe(false);  // Mon 01:00, no Sunday shift
    await db.exec(`update gym_hours set opens='00:00', closes='00:00' where gym_id=${id}`);
    expect(await open('2026-12-07T08:00:00Z')).toBe(true);
  });
});

describe('admin onboarding', () => {
  const gym = {
    name_en: 'New Gym', name_ar: 'نادي جديد', emirate: 'fujairah', city: 'Fujairah', area: 'Corniche',
    lat: 25.12, lng: 56.33, tier: 'standard', payout_fils: 2500, women_only: false, amenities: ['weights'],
  };
  const save = (user: string, value: object) =>
    as(db, user, `select admin_save_gym($1) id`, [JSON.stringify(value)]).then(r => r.rows[0].id);

  it('only a platform admin can save a gym', async () => {
    await expect(save(member, gym)).rejects.toThrow(/ADMIN_ONLY/);
  });

  it('creates a pending gym, sets visit cost from tier, approves and audits', async () => {
    const id = await save(admin, gym);
    const find = async () =>
      (await as(db, admin, `select * from admin_list_gyms() where id=$1`, [id])).rows[0];
    expect(await find()).toMatchObject({ status: 'pending', visit_cost: 1, lat: 25.12 });
    await save(admin, { ...gym, id, tier: 'premium', payout_fils: 5000 });
    expect(await find()).toMatchObject({ visit_cost: 2, payout_fils: 5000 });
    await as(db, admin, `select admin_set_gym_hours($1, $2)`,
      [id, JSON.stringify([{ weekday: 1, opens: '07:00', closes: '22:00' }])]);
    await as(db, admin, `update gyms set status='active' where id=$1`, [id]);
    expect(await search(`p_query => 'New Gym'`)).toHaveLength(1);
    expect((await db.query(`select 1 from audit_log where entity='gyms' and entity_id=$1`, [id])).rows.length).toBeGreaterThanOrEqual(3);
  });

  it('rejects a location outside the UAE', async () => {
    await expect(save(admin, { ...gym, lat: 51.5, lng: -0.1 })).rejects.toThrow(/OUTSIDE_UAE/);
  });
});
