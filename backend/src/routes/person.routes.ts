import { Router } from 'express';
import { PersonController } from '../controllers/person.controller';
import {
  createPersonSchema,
  idParamSchema,
  updatePersonSchema,
} from '../validators/finance.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createPersonRouter(controller: PersonController): Router {
  const router = Router();

  router.get('/', controller.listPersons);
  router.post(
    '/',
    validateRequest({ body: createPersonSchema }),
    controller.createPerson,
  );
  router.put(
    '/:id',
    validateRequest({ params: idParamSchema, body: updatePersonSchema }),
    controller.updatePerson,
  );
  router.delete(
    '/:id',
    validateRequest({ params: idParamSchema }),
    controller.deletePerson,
  );

  return router;
}
