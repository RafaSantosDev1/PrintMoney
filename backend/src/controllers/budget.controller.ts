import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth.middleware';
import { BudgetService } from '../services/budget.service';
import { sendSuccess } from '../utils/api-response';

export class BudgetController {
  constructor(private readonly budgetService: BudgetService) {}

  public listBudgets = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const budgets = await this.budgetService.listBudgets(req.user!.id);
      sendSuccess(res, budgets);
    } catch (error) {
      next(error);
    }
  };

  public createBudget = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const budget = await this.budgetService.createBudget(
        req.user!.id,
        req.body,
      );
      sendSuccess(res, budget, 201);
    } catch (error) {
      next(error);
    }
  };

  public updateBudget = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const id = String(res.locals.validatedParams?.id ?? req.params.id);
      const budget = await this.budgetService.updateBudget(
        req.user!.id,
        id,
        req.body,
      );
      sendSuccess(res, budget);
    } catch (error) {
      next(error);
    }
  };
}
