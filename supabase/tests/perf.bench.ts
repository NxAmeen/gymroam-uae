// Rough timing of the database work, at the PRD's scale target of 500 gyms.
// Run with: `npx vitest run --config supabase/tests/perf.config.js`.
import { it } from 'vitest';
import { buyer, checkout, pay, row } from './billing_helpers';
import { freshDb } from './db';

const percentile = (times: number[], p: number) =>
  [...times].sort((a, b) => a - b)[Math.floor((times.length - 1) * p)].toFixed(1);

async function time(runs: number, work: (i: number) => Promise<unknown>) {
  const times: number[] = [];
  for (let i = 0; i < runs; i++) {
    const start = performance.now();
    await work(i);
    times.push(performance.now() - start);
  }
  return `median ${percentile(times, 0.5)} ms, p95 ${percentile(times, 0.95)} ms`;
}

it('times search and check-in', async () => {
  const db = await freshDb();
  await db.exec(`insert into gyms (name_en,name_ar,emirate,city,area,location,tier,visit_cost,payout_fils,status)
    select 'Bench ' || n, 'نادي ' || n, emirate, city, area,
      extensions.st_translate(location::extensions.geometry, (n % 50) * 0.002, (n % 37) * 0.002)::extensions.geography,
      tier, visit_cost, payout_fils, 'active'
    from gyms cross join generate_series(1, 23) n`);
  const gyms = (await row(db, `select count(*)::int n from gyms`)).n;

  const search = await time(50, () =>
    db.query(`select * from search_gyms(p_lat => 25.2, p_lng => 55.3, p_radius_m => 25000)`),
  );

  const gym = (await row(db, `select id from gyms where name_en='Falcon Fitness Dubai'`)).id;
  const staff = await buyer(db);
  await db.query(`insert into gym_staff (gym_id,user_id,role) values ($1,$2,'staff')`, [gym, staff]);
  const members: string[] = [];
  for (let i = 0; i < 40; i++) {
    const id = await buyer(db);
    await db.query(`update profiles set photo_path = user_id::text || '/p.jpg' where user_id=$1`, [id]);
    await pay(db, await checkout(db, id, 'roam_8'), `bench-${i}`);
    members.push(id);
  }
  const checkin = await time(members.length, async (i) => {
    const { t } = await row(db, `select issue_checkin_token($1,'d','android',null,null,null) t`, [members[i]]);
    const { s } = await row(db, `select scan_checkin($1,$2,$3) s`, [t.jti, staff, gym]);
    await db.query(`select confirm_checkin($1,$2,gen_random_uuid(),true)`, [s.checkin_id, staff]);
  });

  console.log(`gyms: ${gyms}\nsearch: ${search}\ncheck-in (issue + scan + confirm): ${checkin}`);
});
