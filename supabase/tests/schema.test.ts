import { PGlite } from '@electric-sql/pglite';
import { beforeAll, describe, expect, it } from 'vitest';
import { freshDb } from './db';

let db: PGlite;
beforeAll(async () => { db = await freshDb(); });

const rows = async (sql: string) => (await db.query<any>(sql)).rows;

describe('schema and seed', () => {
  it('has every table from the spec', async () => {
    const names = (await rows(`select tablename from pg_tables where schemaname='public'`)).map(r => r.tablename);
    for (const t of ['profiles','devices','gyms','gym_hours','gym_rules','gym_staff','plans','subscriptions',
      'payments','invoices','checkin_tokens','checkins','payouts','companies','company_members','reviews','trips',
      'tickets','audit_log','gym_photos','favourites','consents','visit_ledger','subscription_freezes',
      'webhook_events','app_config','manual_requests','notifications','fraud_flags','rate_limits','deletion_requests']) {
      expect(names, t).toContain(t);
    }
  });

  it('has RLS enabled on every table', async () => {
    const open = await rows(`select c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
      where n.nspname='public' and c.relkind='r' and not c.relrowsecurity and c.relname <> 'spatial_ref_sys'`);
    expect(open).toEqual([]);
  });

  it('has a spatial index on gyms', async () => {
    expect(await rows(`select 1 from pg_indexes where tablename='gyms' and indexdef ilike '%gist%location%'`)).toHaveLength(1);
  });

  it('seeds four plans in fils with Corporate switched off', async () => {
    expect(await rows(`select code, price_fils::int, visits, duration_days, auto_renew, active from plans order by price_fils nulls last`)).toEqual([
      { code: 'trip_pass', price_fils: 17900, visits: 5, duration_days: 7, auto_renew: false, active: true },
      { code: 'roam_8', price_fils: 29900, visits: 8, duration_days: 30, auto_renew: true, active: true },
      { code: 'roam_16', price_fils: 54900, visits: 16, duration_days: 30, auto_renew: true, active: true },
      { code: 'corporate', price_fils: null, visits: null, duration_days: 365, auto_renew: false, active: false },
    ]);
  });

  it('seeds three gyms in each of the seven Emirates', async () => {
    const r = await rows(`select emirate, count(*)::int n from gyms group by emirate`);
    expect(r).toHaveLength(7);
    expect(r.every(x => x.n === 3)).toBe(true);
  });

  it('keeps tier, visit cost and payout consistent', async () => {
    expect(await rows(`select 1 from gyms where (tier='standard' and (visit_cost<>1 or payout_fils not between 2000 and 3000))
      or (tier='premium' and (visit_cost<>2 or payout_fils > 5600))`)).toEqual([]);
  });
});
