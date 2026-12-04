import { createClient } from 'npm:@supabase/supabase-js@2';
import { parseSearch } from './parse.ts';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};
const reply = (body: unknown, status = 200) => Response.json(body, { status, headers: cors });

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const authorization = request.headers.get('Authorization');
  if (!authorization) return reply({ error: 'NOT_SIGNED_IN' }, 401);

  let args: Record<string, unknown>;
  try {
    args = parseSearch(await request.json());
  } catch {
    return reply({ error: 'INVALID_INPUT' }, 400);
  }

  // Runs as the caller, so row level security applies.
  const key = Deno.env.get('SUPABASE_ANON_KEY')!;
  const client = createClient(Deno.env.get('SUPABASE_URL')!, key, {
    global: { headers: { Authorization: authorization } },
  });
  const { data, error } = await client.rpc('search_gyms', args);
  if (error) {
    console.error(error);
    return reply({ error: 'SEARCH_FAILED' }, 500);
  }
  return reply(data);
});
