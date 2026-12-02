import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from './auth.middleware';

export const DEFAULT_USER_ID = 'default-user';

/**
 * Resolves the active user context so every repository query is strictly
 * scoped to that userId. Supports future JWT auth via `req.user` and
 * multi-user testing via `x-user-id` header.
 */
export function resolveUserContext(
  req: AuthenticatedRequest,
  _res: Response,
  next: NextFunction,
): void {
  if (req.user?.id) {
    next();
    return;
  }

  const headerUserId = req.header('x-user-id')?.trim();
  const userId =
    headerUserId && /^[a-zA-Z0-9_-]{3,64}$/.test(headerUserId)
      ? headerUserId
      : DEFAULT_USER_ID;

  req.user = { id: userId, roles: ['user'] };
  next();
}
