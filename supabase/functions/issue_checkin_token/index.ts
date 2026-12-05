import { issueToken } from '../_shared/checkin.ts';
import { checkinDeps, cors, send, userId } from '../_shared/serve.ts';

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const user = await userId(request);
  if (!user) return send({ status: 401, body: { error: 'NOT_SIGNED_IN' } });
  return send(await issueToken(user, await request.json().catch(() => null), checkinDeps()));
});
