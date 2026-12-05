import { createClient } from 'npm:@supabase/supabase-js@2';
import type { Deps, Reply } from './billing.ts';
import type { CheckinDeps } from './checkin.ts';
import type { DeletionDeps } from './operations.ts';
import { MockProvider } from './payments.ts';

const PHOTO_BUCKET = 'profile-photos';

export const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

export const send = ({ status, body }: Reply) => Response.json(body, { status, headers: cors });

const admin = () =>
  createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, {
    auth: { persistSession: false },
  });

export function deps(): Deps {
  const name = Deno.env.get('PAYMENT_PROVIDER');
  // Only the mock exists until a gateway is chosen. Fail closed otherwise.
  if (name !== 'mock') throw new Error(`No payment provider "${name}"`);
  const client = admin();
  return {
    provider: new MockProvider(Deno.env.get('PAYMENT_WEBHOOK_SECRET') ?? ''),
    allowMockPayments: Deno.env.get('ALLOW_MOCK_PAYMENTS') === 'true',
    async rpc(fn, args) {
      const { data, error } = await client.rpc(fn, args);
      if (error) throw error;
      if (Array.isArray(data)) return data;
      // Shape scalar results like a row, keyed by the function name.
      return data == null ? [] : [typeof data === 'object' ? data : { [fn]: data }];
    },
    async payment(id) {
      const { data } = await client.from('payments').select().eq('id', id).maybeSingle();
      return data ?? undefined;
    },
    async isAdmin(userId) {
      const { data } = await client.from('profiles').select('role').eq('user_id', userId).maybeSingle();
      return data?.role === 'platform_admin';
    },
  };
}

/** The signed-in user's id, checked with Supabase Auth. */
export async function userId(request: Request): Promise<string | null> {
  const token = request.headers.get('Authorization')?.replace(/^Bearer /, '');
  if (!token) return null;
  const { data } = await admin().auth.getUser(token);
  return data.user?.id ?? null;
}

export function checkinDeps(): CheckinDeps {
  const client = admin();
  return {
    secret: Deno.env.get('CHECKIN_TOKEN_SECRET') ?? '',
    async call(fn, args) {
      const { data, error } = await client.rpc(fn, args);
      if (error) throw error;
      return data;
    },
    async photoUrl(path) {
      const { data } = await client.storage.from(PHOTO_BUCKET).createSignedUrl(path, 120);
      return data?.signedUrl ?? null;
    },
  };
}

export function deletionDeps(): DeletionDeps {
  const client = admin();
  const check = ({ error }: { error: unknown }) => {
    if (error) throw error;
  };
  return {
    async eraseData(userId) {
      check(await client.rpc('delete_account', { p_user: userId }));
    },
    async removePhotos(userId) {
      const bucket = client.storage.from(PHOTO_BUCKET);
      const { data, error } = await bucket.list(userId);
      if (error) throw error;
      if (data.length) check(await bucket.remove(data.map((file) => `${userId}/${file.name}`)));
    },
    async closeSignIn(userId) {
      // Soft delete: Supabase scrubs the sign-in details but keeps the row that records point to.
      check(await client.auth.admin.deleteUser(userId, true));
    },
  };
}

export async function runPayouts(period: string): Promise<number> {
  const { data, error } = await admin().rpc('run_payouts', { p_period: period });
  if (error) throw error;
  return data;
}
