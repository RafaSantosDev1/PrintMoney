import { z } from 'zod';

const hexColorRegex = /^#[0-9A-Fa-f]{6}$/;

export const idParamSchema = z.object({
  id: z.string().trim().min(1, 'id is required'),
});

export const updateProfileSchema = z.object({
  name: z.string().trim().min(1, 'Name is required').max(80),
  subtitle: z.string().trim().max(160).optional().default(''),
  monthlyReferenceDay: z.coerce.number().int().min(1).max(28).default(1),
  monthlyIncome: z.coerce.number().min(0).max(10_000_000).optional(),
});

export const createPersonSchema = z.object({
  name: z.string().trim().min(1, 'Name is required').max(80),
  role: z.string().trim().min(1).max(60).optional().default('Familiar'),
});

export const updatePersonSchema = z.object({
  name: z.string().trim().min(1, 'Name is required').max(80),
  role: z.string().trim().min(1).max(60).optional().default('Familiar'),
});

export const createCategorySchema = z.object({
  name: z.string().trim().min(1, 'Category name is required').max(60),
  description: z.string().trim().max(160).optional().default(''),
  icon: z.string().trim().min(1).max(40).optional().default('category'),
  colorHex: z
    .string()
    .trim()
    .regex(hexColorRegex, 'colorHex must be a valid hex color like #142B4A')
    .optional()
    .default('#64748B'),
  budgetLimit: z.coerce.number().min(0).max(1_000_000).optional().default(0),
  warningThresholdPercent: z.coerce.number().int().min(10).max(99).optional().default(80),
  notificationsEnabled: z.boolean().optional().default(true),
  budgetId: z.string().trim().min(1).optional(),
});

export const updateCategorySchema = z.object({
  name: z.string().trim().min(1).max(60).optional(),
  description: z.string().trim().max(160).optional(),
  icon: z.string().trim().min(1).max(40).optional(),
  colorHex: z
    .string()
    .trim()
    .regex(hexColorRegex, 'colorHex must be a valid hex color like #142B4A')
    .optional(),
  budgetLimit: z.coerce.number().min(0).max(1_000_000).optional(),
  warningThresholdPercent: z.coerce.number().int().min(10).max(99).optional(),
  notificationsEnabled: z.boolean().optional(),
  budgetId: z.string().trim().min(1).nullable().optional(),
});

export const createBudgetSchema = z.object({
  name: z.string().trim().min(1).max(80).optional().default('Orçamento Mensal'),
  month: z
    .string()
    .trim()
    .regex(/^(\d{4}-\d{2}|general)$/, 'month must be YYYY-MM or general'),
  totalLimit: z.coerce.number().min(0).max(10_000_000),
  notes: z.string().trim().max(300).nullable().optional(),
});

export const updateBudgetSchema = z.object({
  name: z.string().trim().min(1).max(80).optional(),
  totalLimit: z.coerce.number().min(0).max(10_000_000).optional(),
  notes: z.string().trim().max(300).nullable().optional(),
});

export const expenseQuerySchema = z.object({
  categoryId: z.string().trim().min(1).optional(),
  personId: z.string().trim().min(1).optional(),
  month: z
    .string()
    .trim()
    .regex(/^\d{4}-\d{2}$/, 'month must be YYYY-MM')
    .optional(),
});

export const createExpenseSchema = z.object({
  description: z.string().trim().min(1, 'Description is required').max(140),
  amount: z.coerce.number().positive('Amount must be greater than zero').max(10_000_000),
  categoryId: z.string().trim().min(1, 'categoryId is required'),
  date: z.coerce.date(),
  personId: z.string().trim().min(1).nullable().optional(),
  notes: z.string().trim().max(400).nullable().optional(),
});

export const updateExpenseSchema = z.object({
  description: z.string().trim().min(1).max(140).optional(),
  amount: z.coerce.number().positive('Amount must be greater than zero').max(10_000_000).optional(),
  categoryId: z.string().trim().min(1).optional(),
  date: z.coerce.date().optional(),
  personId: z.string().trim().min(1).nullable().optional(),
  notes: z.string().trim().max(400).nullable().optional(),
});

export const updatePreferencesSchema = z.object({
  language: z.enum(['pt', 'en']).optional(),
  themeMode: z.enum(['light', 'dark', 'system']).optional(),
  currencyCode: z.enum(['EUR', 'USD', 'BRL']).optional(),
  currencySymbol: z.enum(['€', '$', 'R$']).optional(),
  showPercentages: z.boolean().optional(),
  compactCategoryCards: z.boolean().optional(),
  notifications: z
    .object({
      enabled: z.boolean().optional(),
      notifyOnApproach: z.boolean().optional(),
      notifyOnReach: z.boolean().optional(),
      notifyOnExceed: z.boolean().optional(),
      defaultWarningThreshold: z.coerce.number().int().min(10).max(99).optional(),
    })
    .optional(),
});

export const statisticsQuerySchema = z.object({
  month: z
    .string()
    .trim()
    .regex(/^\d{4}-\d{2}$/, 'month must be YYYY-MM')
    .optional(),
});
