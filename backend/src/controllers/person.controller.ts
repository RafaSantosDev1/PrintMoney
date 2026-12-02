import { NextFunction, Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth.middleware';
import { PersonService } from '../services/person.service';
import { sendSuccess } from '../utils/api-response';

export class PersonController {
  constructor(private readonly personService: PersonService) {}

  public listPersons = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const persons = await this.personService.listPersons(req.user!.id);
      sendSuccess(res, persons);
    } catch (error) {
      next(error);
    }
  };

  public createPerson = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const person = await this.personService.createPerson(
        req.user!.id,
        req.body,
      );
      sendSuccess(res, person, 201);
    } catch (error) {
      next(error);
    }
  };

  public updatePerson = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const id = String(res.locals.validatedParams?.id ?? req.params.id);
      const person = await this.personService.updatePerson(
        req.user!.id,
        id,
        req.body,
      );
      sendSuccess(res, person);
    } catch (error) {
      next(error);
    }
  };

  public deletePerson = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const id = String(res.locals.validatedParams?.id ?? req.params.id);
      await this.personService.deletePerson(req.user!.id, id);
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  };
}
