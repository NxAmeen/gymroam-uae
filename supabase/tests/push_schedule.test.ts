import { describe, expect, it } from 'vitest';
import { buyer } from './billing_helpers';
import { as, freshDb } from './db';

// Stand-ins for the hosted-only vault and pg_net.
const STUBS = `
  create schema vault;
  create table vault.decrypted_secrets (name text, decrypted_secret text);
  create schema net;
  create table net.calls (url text, headers jsonb);
  create function net.http_post(url text, headers jsonb, body jsonb) returns bigint language sql
  as 'insert into net.calls values (url, headers); select 1::bigint';
`;

describe('scheduled push sender', () => {
  it('calls the sender only when something is waiting and the secrets are set', async () => {
    const db = await freshDb();
    await db.exec(STUBS);
    const calls = async () => (await db.query<any>(`select * from net.calls`)).rows;
    const run = () => db.query(`select dispatch_push()`);

    const user = await buyer(db);
    await db.query(`insert into devices (user_id, device_hash, push_token) values ($1, 'h', 't')`, [user]);
    await db.query(`insert into vault.decrypted_secrets values
      ('project_url', 'https://example.test'), ('cron_secret', 's3cret')`);

    await run();
    expect(await calls()).toHaveLength(0);

    await db.query(`insert into notifications (user_id, channel, template) values ($1, 'push', 'manual_request')`, [user]);
    await run();
    expect(await calls()).toEqual([
      {
        url: 'https://example.test/functions/v1/send_notifications',
        headers: { 'Content-Type': 'application/json', 'x-cron-secret': 's3cret' },
      },
    ]);

    await db.query(`delete from vault.decrypted_secrets where name = 'cron_secret'`);
    await run();
    expect(await calls()).toHaveLength(1);
  });

  it('cannot be run by members', async () => {
    const db = await freshDb();
    const user = await buyer(db);
    await expect(as(db, user, `select dispatch_push()`)).rejects.toThrow(/permission denied/);
  });
});
