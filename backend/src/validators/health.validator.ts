import { z } from 'zod';

export const echoBodySchema = z.object({
  message: z
    .string({ required_error: 'message is required' })
    .trim()
    .min(1, 'message cannot be empty')
    .max(200, 'message must be at most 200 characters'),
});
