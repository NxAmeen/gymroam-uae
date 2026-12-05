import { randomUUID } from 'node:crypto';
import { PGlite } from '@electric-sql/pglite';

export const row = async (db: PGlite, sql: string, params: unknown[] = []) =>
  (await db.query<any>(sql, params)).rows[0];

/** A member who is ready to buy, optionally missing one requirement. */
export async function buyer(db: PGlite, missing?: string) {
  const id = randomUUID();
  await db.query(`insert into auth.users (id) values ($1)`, [id]);
  if (missing !== 'phone') {
    await db.query(`update auth.users set phone=$2, phone_confirmed_at=now() where id=$1`, [id, id.slice(0, 18)]);
  }
  if (missing !== 'profile') {
    await db.query(`update profiles set full_name='Test Buyer', dob='1990-01-01', gender='male',
      emergency_name='A', emergency_phone='+971500000000' where user_id=$1`, [id]);
  }
  if (missing !== 'consents') {
    await db.query(`insert into consents (user_id, kind, version)
      select $1, key, value from jsonb_each_text(current_consent_versions())`, [id]);
  }
  return id;
}

export const checkout = (db: PGlite, user: string, plan: string) =>
  row(db, `select * from create_checkout_payment($1,$2,'mock')`, [user, plan]);

export async function pay(
  db: PGlite,
  payment: { gateway_ref: string; amount_fils: unknown },
  event: string,
  options: { type?: string; amount?: number; token?: string } = {},
) {
  const r = await row(db, `select apply_payment_event('mock',$1,$2,$3,$4,$5,'{}') result`, [
    event, options.type ?? 'paid', payment.gateway_ref,
    options.amount ?? Number(payment.amount_fils), options.token ?? null,
  ]);
  return r.result as string;
}
