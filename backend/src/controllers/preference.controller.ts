import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth.middleware';
import { PreferenceService } from '../services/preference.service';
import { sendSuccess } from '../utils/api-response';

export class PreferenceController {
  constructor(private readonly preferenceService: PreferenceService) {}

  public getPreferences = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const preferences = await this.preferenceService.getPreferences(
        req.user!.id,
      );
      sendSuccess(res, preferences);
    } catch (error) {
      next(error);
    }
  };

  public updatePreferences = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const preferences = await this.preferenceService.updatePreferences(
        req.user!.id,
        req.body,
      );
      sendSuccess(res, preferences);
    } catch (error) {
      next(error);
    }
  };
}
