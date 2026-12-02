import { Router } from 'express';
import { CategoryController } from '../controllers/category.controller';
import {
  createCategorySchema,
  idParamSchema,
  updateCategorySchema,
} from '../validators/finance.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createCategoryRouter(controller: CategoryController): Router {
  const router = Router();

  router.get('/', controller.listCategories);
  router.post(
    '/',
    validateRequest({ body: createCategorySchema }),
    controller.createCategory,
  );
  router.put(
    '/:id',
    validateRequest({ params: idParamSchema, body: updateCategorySchema }),
    controller.updateCategory,
  );
  router.delete(
    '/:id',
    validateRequest({ params: idParamSchema }),
    controller.deleteCategory,
  );

  return router;
}
