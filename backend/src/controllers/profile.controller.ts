import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth.middleware';
import { ProfileService } from '../services/profile.service';
import { sendSuccess } from '../utils/api-response';

export class ProfileController {
  constructor(private readonly profileService: ProfileService) {}

  public getProfile = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const profile = await this.profileService.getProfile(req.user!.id);
      sendSuccess(res, profile);
    } catch (error) {
      next(error);
    }
  };

  public updateProfile = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const profile = await this.profileService.updateProfile(
        req.user!.id,
        req.body,
      );
      sendSuccess(res, profile);
    } catch (error) {
      next(error);
    }
  };

  public deleteUserData = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      await this.profileService.deleteUserData(req.user!.id);
      sendSuccess(res, { deleted: true });
    } catch (error) {
      next(error);
    }
  };
}
