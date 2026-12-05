import { createClient } from 'npm:@supabase/supabase-js@2';
import type { Deps, Reply } from './billing.ts';
import { MockProvider } from './payments.ts';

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
