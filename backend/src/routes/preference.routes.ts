import { Router } from 'express';
import { PreferenceController } from '../controllers/preference.controller';
import { updatePreferencesSchema } from '../validators/finance.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createPreferenceRouter(
  controller: PreferenceController,
): Router {
  const router = Router();

  router.get('/', controller.getPreferences);
  router.put(
    '/',
    validateRequest({ body: updatePreferencesSchema }),
    controller.updatePreferences,
  );

  return router;
}
