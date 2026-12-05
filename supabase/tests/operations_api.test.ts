import { describe, expect, it } from 'vitest';
import { deleteAccount, previousMonth } from '../functions/_shared/operations';

const steps = (failAt?: string) => {
  const done: string[] = [];
  const step = (name: string) => async () => {
    if (name === failAt) throw new Error(name === 'data' ? 'LAST_ADMIN' : 'storage down');
    done.push(name);
  };
  return { done, deps: { eraseData: step('data'), removePhotos: step('photos'), closeSignIn: step('signin') } };
};

describe('delete account', () => {
  it('needs an explicit confirmation', async () => {
    const { done, deps } = steps();
    expect((await deleteAccount('u', {}, deps)).status).toBe(400);
    expect(done).toEqual([]);
  });

  it('erases data, then photos, then sign-in', async () => {
    const { done, deps } = steps();
    expect((await deleteAccount('u', { confirm: true }, deps)).status).toBe(200);
    expect(done).toEqual(['data', 'photos', 'signin']);
  });

  it('destroys nothing when the data step refuses', async () => {
    const { done, deps } = steps('data');
    expect((await deleteAccount('u', { confirm: true }, deps)).body.error).toBe('LAST_ADMIN');
    expect(done).toEqual([]);
  });

  it('keeps sign-in open for a retry when a later step fails', async () => {
    const { done, deps } = steps('photos');
    expect((await deleteAccount('u', { confirm: true }, deps)).status).toBe(500);
    expect(done).toEqual(['data']);
  });
});

it('settles the previous Dubai month', () => {
  expect(previousMonth(new Date('2026-03-31T21:00:00Z'))).toBe('2026-03-01');
  expect(previousMonth(new Date('2026-01-15T00:00:00Z'))).toBe('2025-12-01');
});
