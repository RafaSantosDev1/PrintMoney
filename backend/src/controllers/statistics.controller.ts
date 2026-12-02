import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth.middleware';
import { StatisticsService } from '../services/statistics.service';
import { sendSuccess } from '../utils/api-response';

export class StatisticsController {
  constructor(private readonly statisticsService: StatisticsService) {}

  public getSummary = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const month = res.locals.validatedQuery?.month as string | undefined;
      const summary = await this.statisticsService.getSummary(
        req.user!.id,
        month,
      );
      sendSuccess(res, summary);
    } catch (error) {
      next(error);
    }
  };

  public getCategoryBreakdown = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const month = res.locals.validatedQuery?.month as string | undefined;
      const categories = await this.statisticsService.getCategoryBreakdown(
        req.user!.id,
        month,
      );
      sendSuccess(res, categories);
    } catch (error) {
      next(error);
    }
  };

  public getMonthlyEvolution = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const monthly = await this.statisticsService.getMonthlyEvolution(
        req.user!.id,
      );
      sendSuccess(res, monthly);
    } catch (error) {
      next(error);
    }
  };
}
