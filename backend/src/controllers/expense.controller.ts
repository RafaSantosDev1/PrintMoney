import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth.middleware';
import { ExpenseFilters } from '../repositories/expense.repository';
import { ExpenseService } from '../services/expense.service';
import { sendSuccess } from '../utils/api-response';

export class ExpenseController {
  constructor(private readonly expenseService: ExpenseService) {}

  public listExpenses = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const filters = (res.locals.validatedQuery ?? {}) as ExpenseFilters;
      const expenses = await this.expenseService.listExpenses(
        req.user!.id,
        filters,
      );
      sendSuccess(res, expenses);
    } catch (error) {
      next(error);
    }
  };

  public createExpense = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const expense = await this.expenseService.createExpense(
        req.user!.id,
        req.body,
      );
      sendSuccess(res, expense, 201);
    } catch (error) {
      next(error);
    }
  };

  public updateExpense = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const id = String(res.locals.validatedParams?.id ?? req.params.id);
      const expense = await this.expenseService.updateExpense(
        req.user!.id,
        id,
        req.body,
      );
      sendSuccess(res, expense);
    } catch (error) {
      next(error);
    }
  };

  public deleteExpense = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const id = String(res.locals.validatedParams?.id ?? req.params.id);
      await this.expenseService.deleteExpense(req.user!.id, id);
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  };
}
