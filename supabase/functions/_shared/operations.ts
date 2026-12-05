import { guarded, ok, type Reply } from './billing.ts';

export interface DeletionDeps {
  eraseData(userId: string): Promise<void>;
  removePhotos(userId: string): Promise<void>;
  /** Scrubs the sign-in record and stops further sign-ins. */
  closeSignIn(userId: string): Promise<void>;
}

/** Safe to repeat: if a later step fails, calling again finishes the job. */
export function deleteAccount(userId: string, input: { confirm?: unknown } | null, deps: DeletionDeps): Promise<Reply> {
  return guarded(async () => {
    if (input?.confirm !== true) return { status: 400, body: { error: 'INVALID_INPUT' } };
    // Data first: it can refuse (the last administrator) before anything is destroyed.
    await deps.eraseData(userId);
    await deps.removePhotos(userId);
    await deps.closeSignIn(userId);
    return ok();
  });
}

/** The month before the one `now` falls in, in Dubai. */
export function previousMonth(now: Date): string {
  const dubai = new Date(now.getTime() + 4 * 3600_000);
  return new Date(Date.UTC(dubai.getUTCFullYear(), dubai.getUTCMonth() - 1, 1)).toISOString().slice(0, 10);
}
