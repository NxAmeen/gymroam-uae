// Firebase Cloud Messaging (HTTP v1). Free on the Spark plan. Everything here takes its
// dependencies as arguments so it can be tested without Google.

export interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
}

export interface QueuedPush {
  id: string;
  template: string;
  data: Record<string, unknown>;
  push_token: string;
}

export interface PushMessage {
  token: string;
  notification: { title: string; body: string };
  data: Record<string, string>;
}

const encoder = new TextEncoder();
const TOKEN_URL = 'https://oauth2.googleapis.com/token';
const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

const base64url = (bytes: ArrayBuffer | Uint8Array | string) => {
  const data = typeof bytes === 'string' ? encoder.encode(bytes) : new Uint8Array(bytes as ArrayBuffer);
  let text = '';
  for (const byte of data) text += String.fromCharCode(byte);
  return btoa(text).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
};

/** A PEM private key as the DER bytes that Web Crypto imports. */
export function pemToDer(pem: string): ArrayBuffer {
  const body = pem
    .replace(/-----BEGIN [^-]+-----/, '')
    .replace(/-----END [^-]+-----/, '')
    .replace(/\s+/g, '');
  const raw = atob(body);
  const bytes = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i++) bytes[i] = raw.charCodeAt(i);
  return bytes.buffer;
}

/** A signed JWT that exchanges for a Google access token. */
export async function signAssertion(account: ServiceAccount, nowSeconds: number): Promise<string> {
  const header = base64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = base64url(
    JSON.stringify({
      iss: account.client_email,
      scope: SCOPE,
      aud: TOKEN_URL,
      iat: nowSeconds,
      exp: nowSeconds + 3600,
    }),
  );
  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToDer(account.private_key),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, encoder.encode(`${header}.${claims}`));
  return `${header}.${claims}.${base64url(signature)}`;
}

export async function accessToken(
  account: ServiceAccount,
  fetcher: typeof fetch = fetch,
  now = Date.now(),
): Promise<string> {
  const assertion = await signAssertion(account, Math.floor(now / 1000));
  const response = await fetcher(TOKEN_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!response.ok) throw new Error(`Google token exchange failed: ${response.status}`);
  return (await response.json()).access_token as string;
}

/** Bilingual, short, and free of personal details: the phone shows it on the lock screen. */
const TEMPLATES: Record<string, (data: Record<string, unknown>) => { title: string; body: string }> = {
  checkin_accepted: (data) => ({
    title: 'Checked in · تم تسجيل الدخول',
    body: `Visits left: ${data.visits_left} · الزيارات المتبقية: ${data.visits_left}`,
  }),
  manual_request: () => ({
    title: 'Confirm your visit · أكّد زيارتك',
    body: 'Open the app to confirm. · افتح التطبيق للتأكيد.',
  }),
};

export function buildMessage(item: QueuedPush): PushMessage | null {
  const make = TEMPLATES[item.template];
  if (!make) return null;
  const text = make(item.data);
  return {
    token: item.push_token,
    notification: text,
    data: { template: item.template },
  };
}

export interface DispatchDeps {
  queue(limit: number): Promise<QueuedPush[]>;
  markSent(ids: string[]): Promise<void>;
  clearToken(token: string): Promise<void>;
  send(message: PushMessage): Promise<'sent' | 'unregistered' | 'failed'>;
}

/** Sends one batch. Anything that fails stays queued for the next run. */
export async function dispatch(deps: DispatchDeps, limit = 100) {
  const items = await deps.queue(limit);
  const sent: string[] = [];
  let failed = 0;
  let skipped = 0;
  for (const item of items) {
    const message = buildMessage(item);
    if (!message) {
      // An unknown template would block the queue forever, so drop it.
      sent.push(item.id);
      skipped++;
      continue;
    }
    const result = await deps.send(message);
    if (result === 'sent') sent.push(item.id);
    else if (result === 'unregistered') {
      // The phone uninstalled the app or changed tokens; stop trying this one.
      await deps.clearToken(item.push_token);
      sent.push(item.id);
    } else failed++;
  }
  if (sent.length) await deps.markSent(sent);
  return { sent: sent.length - skipped, skipped, failed };
}

/** The HTTP v1 send call. Google answers 404 UNREGISTERED for dead tokens. */
export async function sendOne(
  projectId: string,
  token: string,
  message: PushMessage,
  fetcher: typeof fetch = fetch,
): Promise<'sent' | 'unregistered' | 'failed'> {
  const response = await fetcher(`https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ message }),
  });
  if (response.ok) return 'sent';
  const body = await response.text();
  return response.status === 404 && body.includes('UNREGISTERED') ? 'unregistered' : 'failed';
}
