import { describe, expect, it } from 'vitest';
import { buildMessage, dispatch, pemToDer, signAssertion, type QueuedPush } from '../functions/_shared/fcm';

const item = (over: Partial<QueuedPush> = {}): QueuedPush => ({
  id: 'n1',
  template: 'checkin_accepted',
  data: { visits_left: 7 },
  push_token: 'token-1',
  ...over,
});

describe('messages', () => {
  it('says how many visits are left, with no personal details', () => {
    const message = buildMessage(item())!;
    expect(message.token).toBe('token-1');
    expect(message.notification.body).toContain('7');
    expect(JSON.stringify(message)).not.toMatch(/gym|name|phone/i);
  });

  it('returns nothing for an unknown template', () => {
    expect(buildMessage(item({ template: 'mystery' }))).toBeNull();
  });
});

describe('the signed assertion for Google', () => {
  it('reads a PEM key and signs a JWT that verifies with the public key', async () => {
    const pair = await crypto.subtle.generateKey(
      { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
      true,
      ['sign', 'verify'],
    );
    const der = new Uint8Array(await crypto.subtle.exportKey('pkcs8', pair.privateKey));
    const pem = `-----BEGIN PRIVATE KEY-----\n${Buffer.from(der).toString('base64')}\n-----END PRIVATE KEY-----\n`;
    expect(new Uint8Array(pemToDer(pem))).toEqual(der);

    const jwt = await signAssertion({ project_id: 'p', client_email: 'x@p.iam', private_key: pem }, 1000);
    const [header, claims, signature] = jwt.split('.');
    expect(JSON.parse(atob(header.replace(/-/g, '+').replace(/_/g, '/')))).toMatchObject({ alg: 'RS256' });
    expect(JSON.parse(atob(claims.replace(/-/g, '+').replace(/_/g, '/')))).toMatchObject({
      iss: 'x@p.iam',
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
    });
    const bytes = Uint8Array.from(atob(signature.replace(/-/g, '+').replace(/_/g, '/')), (c) => c.charCodeAt(0));
    expect(
      await crypto.subtle.verify('RSASSA-PKCS1-v1_5', pair.publicKey, bytes, new TextEncoder().encode(`${header}.${claims}`)),
    ).toBe(true);
  });
});

describe('dispatch', () => {
  const run = (sends: Record<string, 'sent' | 'unregistered' | 'failed'>, queue: QueuedPush[]) => {
    const marked: string[][] = [];
    const cleared: string[] = [];
    return {
      marked,
      cleared,
      result: dispatch({
        queue: async () => queue,
        markSent: async (ids) => void marked.push(ids),
        clearToken: async (token) => void cleared.push(token),
        send: async (message) => sends[message.token],
      }),
    };
  };

  it('marks what was delivered and leaves failures queued', async () => {
    const r = run({ a: 'sent', b: 'failed' }, [item({ id: 'n1', push_token: 'a' }), item({ id: 'n2', push_token: 'b' })]);
    expect(await r.result).toEqual({ sent: 1, skipped: 0, failed: 1 });
    expect(r.marked).toEqual([['n1']]);
  });

  it('forgets a dead token and drops the message', async () => {
    const r = run({ dead: 'unregistered' }, [item({ id: 'n1', push_token: 'dead' })]);
    await r.result;
    expect(r.cleared).toEqual(['dead']);
    expect(r.marked).toEqual([['n1']]);
  });

  it('does not block the queue on an unknown template', async () => {
    const r = run({}, [item({ id: 'n1', template: 'mystery' })]);
    expect(await r.result).toEqual({ sent: 0, skipped: 1, failed: 0 });
    expect(r.marked).toEqual([['n1']]);
  });
});
