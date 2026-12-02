import { PrismaClient } from '@prisma/client';
import { DEFAULT_CATEGORIES } from '../config/default-categories';

export function getCurrentMonthKey(): string {
  const now = new Date();
  const year = now.getUTCFullYear();
  const month = String(now.getUTCMonth() + 1).padStart(2, '0');
  return `${year}-${month}`;
}

/**
 * Ensures a user exists in SQLite with initial profile, general budget,
 * 10 starter categories (with 0 limits and 0 expenses), and preferences.
 */
export class UserBootstrapRepository {
  constructor(private readonly prisma: PrismaClient) {}

  public async ensureUserInitialized(
    userId: string,
    options?: { themeMode?: string },
  ): Promise<void> {
    const existing = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true },
    });

    if (existing) {
      return;
    }

    const themeMode = options?.themeMode ?? 'system';

    await this.prisma.$transaction(async (tx) => {
      await tx.user.create({
        data: { id: userId },
      });

      await tx.profile.create({
        data: {
          userId,
          name: 'Utilizador',
          subtitle: 'Organização pessoal e familiar',
          monthlyReferenceDay: 1,
        },
      });

      await tx.person.create({
        data: {
          userId,
          name: 'Titular',
          role: 'Principal',
        },
      });

      const budget = await tx.budget.create({
        data: {
          userId,
          name: 'Orçamento Mensal',
          month: 'general',
          totalLimit: 0,
        },
      });

      for (const template of DEFAULT_CATEGORIES) {
        await tx.category.create({
          data: {
            userId,
            budgetId: budget.id,
            slug: template.slug,
            name: template.name,
            description: template.description,
            icon: template.icon,
            colorHex: template.colorHex,
            budgetLimit: 0,
            warningThresholdPercent: template.warningThresholdPercent,
            notificationsEnabled: template.notificationsEnabled,
            isDefault: true,
          },
        });
      }

      await tx.notificationPreference.create({
        data: {
          userId,
          enabled: true,
          notifyOnApproach: true,
          notifyOnReach: true,
          notifyOnExceed: true,
          defaultWarningThreshold: 80,
        },
      });

      await tx.userPreference.create({
        data: {
          userId,
          language: 'pt',
          themeMode,
          currencyCode: 'EUR',
          currencySymbol: '€',
          showPercentages: true,
          compactCategoryCards: false,
        },
      });
    });
  }

  /**
   * Deletes all user-owned financial/profile data and recreates a clean account
   * shell while preserving the user's selected appearance (themeMode).
   */
  public async deleteAndResetUserData(userId: string): Promise<void> {
    const existingPref = await this.prisma.userPreference.findUnique({
      where: { userId },
      select: { themeMode: true },
    });

    await this.prisma.user.deleteMany({
      where: { id: userId },
    });

    await this.ensureUserInitialized(userId, {
      themeMode: existingPref?.themeMode ?? 'system',
    });
  }
}
