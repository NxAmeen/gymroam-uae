import { manageSubscription, runRenewals } from '../_shared/billing.ts';
import { cors, deps, send, userId } from '../_shared/serve.ts';

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const input = await request.json().catch(() => null);

  // The scheduler has no user; it proves itself with a shared secret.
  if (input?.action === 'run_renewals') {
    const secret = Deno.env.get('CRON_SECRET');
    if (!secret || request.headers.get('x-cron-secret') !== secret) {
      return send({ status: 403, body: { error: 'FORBIDDEN' } });
    }
    return send(await runRenewals(deps()));
  }

  const user = await userId(request);
  if (!user) return send({ status: 401, body: { error: 'NOT_SIGNED_IN' } });
  return send(await manageSubscription(user, input, deps()));
});
