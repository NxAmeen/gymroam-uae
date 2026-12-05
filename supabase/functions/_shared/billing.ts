import type { PaymentProvider, SignedEvent } from './payments.ts';

// deno-lint-ignore no-explicit-any
type Row = any;

export interface Deps {
  provider: PaymentProvider;
  allowMockPayments: boolean;
  /** Calls a database function as the service role. */
  rpc(name: string, args: Record<string, unknown>): Promise<Row[]>;
  payment(id: string): Promise<Row | undefined>;
  isAdmin(userId: string): Promise<boolean>;
}

export interface Reply {
  status: number;
  body: Record<string, unknown>;
}

export const ok = (body: Record<string, unknown> = { ok: true }): Reply => ({ status: 200, body });
export const fail = (status: number, error: string): Reply => ({ status, body: { error } });

/** Database rules raise short upper-case codes; anything else is an internal error. */
export async function guarded(run: () => Promise<Reply>): Promise<Reply> {
  try {
    return await run();
  } catch (error) {
    const message = (error as { message?: string }).message ?? '';
    if (/^[A-Z_]+$/.test(message)) return fail(400, message);
    console.error(error);
    return fail(500, 'INTERNAL');
  }
}

export function createCheckout(userId: string, input: Row, deps: Deps): Promise<Reply> {
  return guarded(async () => {
    if (typeof input?.plan_code !== 'string') return fail(400, 'INVALID_INPUT');
    const [limit] = await deps.rpc('rate_limit_hit', {
      p_key: `checkout:${userId}`,
      p_max: 10,
      p_window_seconds: 600,
    });
    if (limit.rate_limit_hit !== true) return fail(429, 'RATE_LIMITED');
    // The price comes from the database; nothing else from the request is used.
    const [payment] = await deps.rpc('create_checkout_payment', {
      p_user: userId,
      p_plan_code: input.plan_code,
      p_provider: deps.provider.name,
    });
    const amountFils = Number(payment.amount_fils);
    return ok({
      payment_id: payment.id,
      amount_fils: amountFils,
      checkout_url: await deps.provider.createCheckout({ gatewayRef: payment.gateway_ref, amountFils }),
    });
  });
}

export function paymentWebhook(body: string, signature: string | null, deps: Deps): Promise<Reply> {
  return guarded(async () => {
    const event = await deps.provider.verifyWebhook(body, signature);
    if (!event) return fail(401, 'BAD_SIGNATURE');
    const [row] = await deps.rpc('apply_payment_event', {
      p_provider: deps.provider.name,
      p_event_id: event.id,
      p_type: event.type,
      p_gateway_ref: event.gateway_ref,
      p_amount_fils: event.amount_fils,
      p_token_ref: event.token_ref ?? null,
      p_payload: event,
    });
    return ok({ result: row.apply_payment_event });
  });
}

const deliver = (event: SignedEvent, deps: Deps) => paymentWebhook(event.body, event.signature, deps);

export function manageSubscription(userId: string, input: Row, deps: Deps): Promise<Reply> {
  return guarded(async () => {
    switch (input?.action) {
      case 'cancel':
      case 'resume':
        await deps.rpc('set_auto_renew', { p_user: userId, p_on: input.action === 'resume' });
        return ok();
      case 'freeze':
        if (!Number.isInteger(input.days)) return fail(400, 'INVALID_INPUT');
        await deps.rpc('freeze_subscription', { p_user: userId, p_days: input.days });
        return ok();
      case 'mock_pay': {
        // Stands in for the gateway's payment page. Off unless explicitly allowed.
        const provider = deps.provider;
        if (!deps.allowMockPayments || provider.name !== 'mock' || !('sign' in provider)) {
          return fail(403, 'MOCK_DISABLED');
        }
        const payment = await deps.payment(String(input.payment_id));
        if (!payment || payment.user_id !== userId) return fail(404, 'UNKNOWN_PAYMENT');
        const mock = provider as import('./payments.ts').MockProvider;
        return deliver(
          await mock.sign({
            id: `mock_pay_${payment.id}_${input.success === true}`,
            type: input.success === true ? 'paid' : 'failed',
            gateway_ref: payment.gateway_ref,
            amount_fils: Number(payment.amount_fils),
            token_ref: `mock_card_${userId}`,
          }),
          deps,
        );
      }
      case 'refund': {
        if (!(await deps.isAdmin(userId))) return fail(403, 'ADMIN_ONLY');
        const payment = await deps.payment(String(input.payment_id));
        const amount = input.amount_fils;
        const left = payment ? Number(payment.amount_fils) - Number(payment.refunded_fils) : 0;
        // Checked before money moves; the database checks again when recording.
        if (!payment || !['paid', 'part_refunded'].includes(payment.status)) return fail(400, 'NOT_REFUNDABLE');
        if (!Number.isInteger(amount) || amount <= 0 || amount > left) return fail(400, 'REFUND_AMOUNT');
        await deps.provider.refund({ gatewayRef: payment.gateway_ref, amountFils: amount });
        await deps.rpc('record_refund', { p_payment: payment.id, p_amount_fils: amount, p_admin: userId });
        return ok();
      }
      default:
        return fail(400, 'INVALID_INPUT');
    }
  });
}

/** Scheduled: expire finished terms and charge renewals that are due. */
export function runRenewals(deps: Deps): Promise<Reply> {
  return guarded(async () => {
    let charged = 0;
    let failed = 0;
    for (const due of await deps.rpc('run_subscription_maintenance', {})) {
      // One member's failure must not stop the others.
      try {
        const [payment] = await deps.rpc('create_renewal_payment', {
          p_sub: due.subscription_id,
          p_provider: deps.provider.name,
        });
        if (!payment) continue;
        const event = await deps.provider.chargeSaved({
          gatewayRef: payment.gateway_ref,
          amountFils: Number(payment.amount_fils),
          tokenRef: due.gateway_token_ref,
        });
        if (event) await deliver(event, deps);
        charged++;
      } catch (error) {
        console.error(error);
        failed++;
      }
    }
    return ok({ charged, failed });
  });
}
