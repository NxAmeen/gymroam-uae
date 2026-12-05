/** What a payment gateway must provide. Card details are only ever entered on the gateway's side. */
export interface PaymentProvider {
  readonly name: string;
  /** Returns the hosted page (or SDK reference) where the member pays. */
  createCheckout(payment: { gatewayRef: string; amountFils: number }): Promise<string>;
  /** Charges a saved payment method for a renewal. The result arrives as a webhook. */
  chargeSaved(payment: { gatewayRef: string; amountFils: number; tokenRef: string }): Promise<SignedEvent | null>;
  refund(refund: { gatewayRef: string; amountFils: number }): Promise<void>;
  /** Returns the event only if the signature is genuine and recent. */
  verifyWebhook(body: string, signature: string | null): Promise<PaymentEvent | null>;
}

export interface PaymentEvent {
  id: string;
  type: 'paid' | 'failed';
  gateway_ref: string;
  amount_fils: number;
  token_ref?: string;
}

export interface SignedEvent {
  body: string;
  signature: string;
}

const TOLERANCE_MS = 5 * 60_000;
const encoder = new TextEncoder();

/** Stand-in gateway for development. No money moves. */
export class MockProvider implements PaymentProvider {
  readonly name = 'mock';

  constructor(private readonly secret: string) {
    if (!secret) throw new Error('PAYMENT_WEBHOOK_SECRET is not set');
  }

  createCheckout({ gatewayRef }: { gatewayRef: string }) {
    return Promise.resolve(`mock://checkout/${gatewayRef}`);
  }

  chargeSaved(payment: { gatewayRef: string; amountFils: number; tokenRef: string }) {
    return this.sign({
      id: `renew_${payment.gatewayRef}`,
      type: 'paid',
      gateway_ref: payment.gatewayRef,
      amount_fils: payment.amountFils,
      token_ref: payment.tokenRef,
    });
  }

  refund() {
    return Promise.resolve();
  }

  async sign(event: PaymentEvent, at = Date.now()): Promise<SignedEvent> {
    const body = JSON.stringify(event);
    const mac = await crypto.subtle.sign('HMAC', await this.key(), encoder.encode(`${at}.${body}`));
    const hex = [...new Uint8Array(mac)].map((b) => b.toString(16).padStart(2, '0')).join('');
    return { body, signature: `t=${at},v1=${hex}` };
  }

  async verifyWebhook(body: string, signature: string | null): Promise<PaymentEvent | null> {
    const match = /^t=(\d+),v1=([0-9a-f]{64})$/.exec(signature ?? '');
    if (!match) return null;
    const [, at, hex] = match;
    if (Math.abs(Date.now() - Number(at)) > TOLERANCE_MS) return null;
    const mac = Uint8Array.from(hex.match(/../g)!, (pair) => parseInt(pair, 16));
    const genuine = await crypto.subtle.verify('HMAC', await this.key(), mac, encoder.encode(`${at}.${body}`));
    return genuine ? (JSON.parse(body) as PaymentEvent) : null;
  }

  private key() {
    return crypto.subtle.importKey(
      'raw',
      encoder.encode(this.secret),
      { name: 'HMAC', hash: 'SHA-256' },
      false,
      ['sign', 'verify'],
    );
  }
}
