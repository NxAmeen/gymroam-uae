import { deleteAccount } from '../_shared/operations.ts';
import { cors, deletionDeps, send, userId } from '../_shared/serve.ts';

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const user = await userId(request);
  if (!user) return send({ status: 401, body: { error: 'NOT_SIGNED_IN' } });
  return send(await deleteAccount(user, await request.json().catch(() => null), deletionDeps()));
});
