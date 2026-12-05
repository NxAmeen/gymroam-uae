import { fail, guarded, ok, type Reply } from './billing.ts';
import { sha256, signToken, verifyToken } from './token.ts';

// deno-lint-ignore no-explicit-any
type Row = any;

export interface CheckinDeps {
  secret: string;
  /** Calls a database function as the service role and returns its value. */
  call(fn: string, args: Record<string, unknown>): Promise<Row>;
  /** A short-lived link to a member's photo. */
  photoUrl(path: string): Promise<string | null>;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const isId = (value: unknown): value is string => typeof value === 'string' && UUID.test(value);
const number = (value: unknown) => (typeof value === 'number' && Number.isFinite(value) ? value : null);

/** Member actions: get a QR token, move to this phone, answer a manual request. */
export function issueToken(userId: string, input: Row, deps: CheckinDeps): Promise<Reply> {
  return guarded(async () => {
    if (input?.action === 'respond_manual') {
      if (!isId(input.request_id)) return fail(400, 'INVALID_INPUT');
      return ok(
        await deps.call('respond_manual_request', {
          p_user: userId,
          p_request: input.request_id,
          p_accept: input.accept === true,
        }),
      );
    }
    if (typeof input?.device_id !== 'string' || input.device_id.length < 16 || input.device_id.length > 200) {
      return fail(400, 'INVALID_INPUT');
    }
    const device = {
      p_user: userId,
      p_hash: await sha256(input.device_id),
      p_platform: String(input.platform ?? '').slice(0, 20),
    };
    if (input.action === 'register_push') {
      if (typeof input.push_token !== 'string') return fail(400, 'INVALID_INPUT');
      await deps.call('set_push_token', { p_user: userId, p_hash: device.p_hash, p_token: input.push_token });
      return ok();
    }
    if (input.action === 'bind_device') {
      await deps.call('bind_device', device);
      return ok();
    }
    const row = await deps.call('issue_checkin_token', {
      ...device,
      p_lat: number(input.lat),
      p_lng: number(input.lng),
      p_accuracy_m: number(input.accuracy_m),
    });
    return ok({ token: await signToken(row.jti, userId, deps.secret), expires_at: row.expires_at });
  });
}

/** Reception actions. The database checks that the caller is assigned to the gym. */
export function redeem(staffId: string, input: Row, deps: CheckinDeps): Promise<Reply> {
  return guarded(async () => {
    switch (input?.step) {
      case 'validate': {
        if (!isId(input.gym_id) || typeof input.token !== 'string') return fail(400, 'INVALID_INPUT');
        const jti = await verifyToken(input.token, deps.secret);
        if (!jti) return fail(400, 'TOKEN_INVALID');
        const result = await deps.call('scan_checkin', { p_jti: jti, p_staff: staffId, p_gym: input.gym_id });
        const { photo_path, ...rest } = result;
        return ok(photo_path ? { ...rest, photo_url: await deps.photoUrl(photo_path) } : rest);
      }
      case 'confirm':
        if (!isId(input.checkin_id) || !isId(input.idempotency_key)) return fail(400, 'INVALID_INPUT');
        return ok(
          await deps.call('confirm_checkin', {
            p_checkin: input.checkin_id,
            p_staff: staffId,
            p_key: input.idempotency_key,
            p_override: input.override === true,
          }),
        );
      case 'decline':
        if (!isId(input.checkin_id)) return fail(400, 'INVALID_INPUT');
        return ok(await deps.call('decline_checkin', { p_checkin: input.checkin_id, p_staff: staffId }));
      case 'manual':
        if (!isId(input.gym_id) || typeof input.phone !== 'string') return fail(400, 'INVALID_INPUT');
        return ok(
          await deps.call('create_manual_request', { p_staff: staffId, p_gym: input.gym_id, p_phone: input.phone }),
        );
      default:
        return fail(400, 'INVALID_INPUT');
    }
  });
}
