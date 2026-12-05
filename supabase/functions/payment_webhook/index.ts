// Called by the gateway, so there is no user token: the signature is the authentication.
import { paymentWebhook } from '../_shared/billing.ts';
import { deps, send } from '../_shared/serve.ts';

Deno.serve(async (request) => {
  if (request.method !== 'POST') return send({ status: 405, body: { error: 'POST_ONLY' } });
  return send(await paymentWebhook(await request.text(), request.headers.get('x-payment-signature'), deps()));
});
