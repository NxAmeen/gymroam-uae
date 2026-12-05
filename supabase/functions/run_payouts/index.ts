// For the monthly schedule. Administrators run payouts from the portal instead.
import { previousMonth } from '../_shared/operations.ts';
import { runPayouts, send } from '../_shared/serve.ts';

Deno.serve(async (request) => {
  const secret = Deno.env.get('CRON_SECRET');
  if (!secret || request.headers.get('x-cron-secret') !== secret) {
    return send({ status: 403, body: { error: 'FORBIDDEN' } });
  }
  const period = previousMonth(new Date());
  return send({ status: 200, body: { period, statements: await runPayouts(period) } });
});
