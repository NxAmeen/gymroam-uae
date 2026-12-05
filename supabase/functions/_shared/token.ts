// The QR payload: gr1.<jti>.<mac>. Expiry, single use and device are checked in the database.
const encoder = new TextEncoder();

const key = (secret: string) => {
  if (!secret) throw new Error('CHECKIN_TOKEN_SECRET is not set');
  return crypto.subtle.importKey('raw', encoder.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, [
    'sign',
    'verify',
  ]);
};

const toHex = (buffer: ArrayBuffer) =>
  [...new Uint8Array(buffer)].map((b) => b.toString(16).padStart(2, '0')).join('');

export async function signToken(jti: string, userId: string, secret: string): Promise<string> {
  const payload = `gr1.${jti}.${userId}`;
  const mac = await crypto.subtle.sign('HMAC', await key(secret), encoder.encode(payload));
  return `${payload}.${toHex(mac)}`;
}

/** The token id, or null if the signature is not ours. */
export async function verifyToken(token: string, secret: string): Promise<string | null> {
  const match = /^(gr1\.([0-9a-f-]{36})\.[^.]+)\.([0-9a-f]{64})$/.exec(token);
  if (!match) return null;
  const [, payload, jti, hex] = match;
  const mac = Uint8Array.from(hex.match(/../g)!, (pair) => parseInt(pair, 16));
  const genuine = await crypto.subtle.verify('HMAC', await key(secret), mac, encoder.encode(payload));
  return genuine ? jti : null;
}

export async function sha256(value: string): Promise<string> {
  return toHex(await crypto.subtle.digest('SHA-256', encoder.encode(value)));
}
