import { readdirSync, readFileSync } from 'node:fs';
import { PGlite } from '@electric-sql/pglite';
import { postgis } from '@electric-sql/pglite-postgis';

const root = new URL('..', import.meta.url);
const read = (path: string) => readFileSync(new URL(path, root), 'utf8');

export async function freshDb() {
  const db = new PGlite({ extensions: { postgis } });
  await db.exec(read('tests/stub.sql'));
  for (const file of readdirSync(new URL('migrations', root)).sort()) {
    await db.exec(read(`migrations/${file}`));
  }
  await db.exec(read('seed.sql'));
  return db;
}

/** Runs one statement as a signed-in user, with RLS applied. */
export async function as(db: PGlite, userId: string, sql: string, params: unknown[] = []) {
  await db.query(`select set_config('request.jwt.claim.sub', $1, false)`, [userId]);
  await db.exec('set role authenticated');
  try {
    return await db.query<any>(sql, params);
  } finally {
    await db.exec(`reset role; select set_config('request.jwt.claim.sub', '', false)`);
  }
}
