import { Router } from 'express';
import { ProfileController } from '../controllers/profile.controller';
import { updateProfileSchema } from '../validators/finance.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createProfileRouter(controller: ProfileController): Router {
  const router = Router();

  router.get('/', controller.getProfile);
  router.put(
    '/',
    validateRequest({ body: updateProfileSchema }),
    controller.updateProfile,
  );
  router.delete('/data', controller.deleteUserData);

  return router;
}
