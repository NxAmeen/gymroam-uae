import { randomUUID } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { buyer, checkout, pay, row } from './billing_helpers';
import { freshDb } from './db';

describe('push queue', () => {
  it('gives up on a message that is more than an hour old', async () => {
    const db = await freshDb();
    const user = await buyer(db);
    await db.query(`insert into devices (user_id, device_hash, push_token) values ($1, $2, 't')`, [user, 'c'.repeat(64)]);
    await db.query(
      `insert into notifications (user_id, channel, template, created_at)
       values ($1, 'push', 'old', now() - interval '61 minutes'), ($1, 'push', 'recent', now() - interval '59 minutes')`,
      [user],
    );

    const queue = (await db.query<any>(`select template from push_queue(100)`)).rows;
    expect(queue.map((n) => n.template)).toEqual(['recent']);
  });

  it('sends only to members with a registered phone, once', async () => {
    const db = await freshDb();
    const gym = (await row(db, `select id from gyms where name_en='Falcon Fitness Dubai'`)).id;
    const staff = await buyer(db);
    await db.query(`insert into gym_staff (gym_id,user_id,role) values ($1,$2,'staff')`, [gym, staff]);
    const user = await buyer(db);
    await db.query(`update profiles set photo_path = user_id::text || '/p.jpg' where user_id=$1`, [user]);
    await pay(db, await checkout(db, user, 'roam_8'), 'push-evt');
    const hash = 'a'.repeat(64);
    await db.query(`select set_push_token($1,$2,'fcm-token-1')`, [user, hash]).catch(() => undefined);
    await expect(db.query(`select set_push_token($1,$2,'x')`, [user, 'b'.repeat(64)])).rejects.toThrow('WRONG_DEVICE');

    await db.query(`insert into devices (user_id, device_hash) values ($1, $2)`, [user, hash]);
    await db.query(`select set_push_token($1,$2,'fcm-token-1')`, [user, hash]);
    const { jti } = (await row(db, `select issue_checkin_token($1,$2,'android',null,null,null) t`, [user, hash])).t;
    const scanned = (await row(db, `select scan_checkin($1,$2,$3) s`, [jti, staff, gym])).s;
    await db.query(`select confirm_checkin($1,$2,$3,true)`, [scanned.checkin_id, staff, randomUUID()]);

    const queue = (await db.query<any>(`select * from push_queue(100)`)).rows;
    expect(queue).toHaveLength(1);
    expect(queue[0]).toMatchObject({ template: 'checkin_accepted', push_token: 'fcm-token-1' });

    await db.query(`select mark_notifications_sent($1)`, [[queue[0].id]]);
    expect((await db.query(`select * from push_queue(100)`)).rows).toHaveLength(0);
  });
});
