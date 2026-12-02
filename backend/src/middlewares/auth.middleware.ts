import { NextFunction, Request, Response } from 'express';
import { ForbiddenError, UnauthorizedError } from '../utils/app-error';

export interface AuthenticatedPrincipal {
  id: string;
  roles: string[];
}

export interface AuthenticatedRequest extends Request {
  user?: AuthenticatedPrincipal;
}

export type TokenVerifier = (
  token: string,
) => Promise<AuthenticatedPrincipal> | AuthenticatedPrincipal;

/**
 * Reusable Bearer-token authentication middleware.
 * Supply a concrete JWT verifier when authentication is enabled.
 */
export function authenticate(verifyToken: TokenVerifier) {
  return async (
    req: AuthenticatedRequest,
    _res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const authHeader = req.headers.authorization;
      if (!authHeader || !authHeader.startsWith('Bearer ')) {
        throw new UnauthorizedError('Missing or invalid Authorization header.');
      }

      const token = authHeader.slice('Bearer '.length).trim();
      if (!token) {
        throw new UnauthorizedError('Bearer token is empty.');
      }

      req.user = await verifyToken(token);
      next();
    } catch (error) {
      if (error instanceof UnauthorizedError) {
        next(error);
        return;
      }
      next(new UnauthorizedError('Invalid or expired authentication token.'));
    }
  };
}

/**
 * Role-based authorization middleware to pair with `authenticate(...)`.
 */
export function authorize(...allowedRoles: string[]) {
  return (
    req: AuthenticatedRequest,
    _res: Response,
    next: NextFunction,
  ): void => {
    if (!req.user) {
      next(new UnauthorizedError());
      return;
    }

    const hasRole = req.user.roles.some((role) => allowedRoles.includes(role));
    if (!hasRole) {
      next(new ForbiddenError('You do not have permission for this action.'));
      return;
    }

    next();
  };
}
