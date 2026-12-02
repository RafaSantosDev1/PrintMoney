import { NextFunction, Request, Response } from 'express';
import { HealthService } from '../services/health.service';
import { sendSuccess } from '../utils/api-response';

export class HealthController {
  constructor(private readonly healthService: HealthService) {}

  public getHealth = async (
    _req: Request,
    res: Response,
    next: NextFunction,
  ): Promise<void> => {
    try {
      const status = await this.healthService.getHealthStatus();
      const httpStatus = status.status === 'ok' ? 200 : 503;
      sendSuccess(res, status, httpStatus);
    } catch (error) {
      next(error);
    }
  };

  public echo = (req: Request, res: Response, next: NextFunction): void => {
    try {
      const { message } = req.body as { message: string };
      const payload = this.healthService.createEcho(message);
      sendSuccess(res, payload, 200);
    } catch (error) {
      next(error);
    }
  };
}
