// For a schedule of every few minutes. Sends queued push messages.
import { dispatch } from '../_shared/fcm.ts';
import { pushDeps, send } from '../_shared/serve.ts';

Deno.serve(async (request) => {
  const secret = Deno.env.get('CRON_SECRET');
  if (!secret || request.headers.get('x-cron-secret') !== secret) {
    return send({ status: 403, body: { error: 'FORBIDDEN' } });
  }
  return send({ status: 200, body: await dispatch(pushDeps()) });
});
