import { createCheckout } from '../_shared/billing.ts';
import { cors, deps, send, userId } from '../_shared/serve.ts';

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const user = await userId(request);
  if (!user) return send({ status: 401, body: { error: 'NOT_SIGNED_IN' } });
  const input = await request.json().catch(() => null);
  return send(await createCheckout(user, input, deps()));
});
