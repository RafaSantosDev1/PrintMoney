import { describe, expect, it } from 'vitest';
import { hashPassword, verifyPassword } from '../../src/utils/password.util';

describe('password.util', () => {
  it('hashes and verifies a valid password', async () => {
    const hash = await hashPassword('StrongPass123!');

    expect(hash).toContain(':');
    expect(hash).not.toContain('StrongPass123!');
    await expect(verifyPassword('StrongPass123!', hash)).resolves.toBe(true);
    await expect(verifyPassword('WrongPass123!', hash)).resolves.toBe(false);
  });

  it('uses unique salts for identical passwords', async () => {
    const hashA = await hashPassword('SamePassword123!');
    const hashB = await hashPassword('SamePassword123!');

    expect(hashA).not.toBe(hashB);
  });

  it('rejects passwords shorter than 8 characters', async () => {
    await expect(hashPassword('short')).rejects.toThrow(/at least 8/i);
  });
});
