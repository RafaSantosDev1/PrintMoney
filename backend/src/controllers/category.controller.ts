import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth.middleware';
import { CategoryService } from '../services/category.service';
import { sendSuccess } from '../utils/api-response';

export class CategoryController {
  constructor(private readonly categoryService: CategoryService) {}

  public listCategories = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const categories = await this.categoryService.listCategories(req.user!.id);
      sendSuccess(res, categories);
    } catch (error) {
      next(error);
    }
  };

  public createCategory = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const category = await this.categoryService.createCategory(
        req.user!.id,
        req.body,
      );
      sendSuccess(res, category, 201);
    } catch (error) {
      next(error);
    }
  };

  public updateCategory = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const id = String(res.locals.validatedParams?.id ?? req.params.id);
      const category = await this.categoryService.updateCategory(
        req.user!.id,
        id,
        req.body,
      );
      sendSuccess(res, category);
    } catch (error) {
      next(error);
    }
  };

  public deleteCategory = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const id = String(res.locals.validatedParams?.id ?? req.params.id);
      await this.categoryService.deleteCategory(req.user!.id, id);
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  };
}
