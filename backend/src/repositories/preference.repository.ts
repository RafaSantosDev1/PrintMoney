import {
  NotificationPreference,
  PrismaClient,
  UserPreference,
} from '@prisma/client';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface CombinedPreferences {
  language: string;
  themeMode: string;
  currencyCode: string;
  currencySymbol: string;
  showPercentages: boolean;
  compactCategoryCards: boolean;
  notifications: {
    enabled: boolean;
    notifyOnApproach: boolean;
    notifyOnReach: boolean;
    notifyOnExceed: boolean;
    defaultWarningThreshold: number;
  };
}

export interface UpdatePreferencesInput {
  language?: string;
  themeMode?: string;
  currencyCode?: string;
  currencySymbol?: string;
  showPercentages?: boolean;
  compactCategoryCards?: boolean;
  notifications?: {
    enabled?: boolean;
    notifyOnApproach?: boolean;
    notifyOnReach?: boolean;
    notifyOnExceed?: boolean;
    defaultWarningThreshold?: number;
  };
}

function mapCombined(
  userPref: UserPreference,
  notifPref: NotificationPreference,
): CombinedPreferences {
  return {
    language: userPref.language,
    themeMode: userPref.themeMode,
    currencyCode: userPref.currencyCode,
    currencySymbol: userPref.currencySymbol,
    showPercentages: userPref.showPercentages,
    compactCategoryCards: userPref.compactCategoryCards,
    notifications: {
      enabled: notifPref.enabled,
      notifyOnApproach: notifPref.notifyOnApproach,
      notifyOnReach: notifPref.notifyOnReach,
      notifyOnExceed: notifPref.notifyOnExceed,
      defaultWarningThreshold: notifPref.defaultWarningThreshold,
    },
  };
}

export class PreferenceRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly bootstrap: UserBootstrapRepository,
  ) {}

  public async getPreferences(userId: string): Promise<CombinedPreferences> {
    await this.bootstrap.ensureUserInitialized(userId);
    const [userPref, notifPref] = await Promise.all([
      this.prisma.userPreference.findUniqueOrThrow({ where: { userId } }),
      this.prisma.notificationPreference.findUniqueOrThrow({ where: { userId } }),
    ]);

    return mapCombined(userPref, notifPref);
  }

  public async updatePreferences(
    userId: string,
    input: UpdatePreferencesInput,
  ): Promise<CombinedPreferences> {
    await this.bootstrap.ensureUserInitialized(userId);

    const [userPref, notifPref] = await this.prisma.$transaction([
      this.prisma.userPreference.update({
        where: { userId },
        data: {
          ...(input.language !== undefined ? { language: input.language } : {}),
          ...(input.themeMode !== undefined ? { themeMode: input.themeMode } : {}),
          ...(input.currencyCode !== undefined
            ? { currencyCode: input.currencyCode }
            : {}),
          ...(input.currencySymbol !== undefined
            ? { currencySymbol: input.currencySymbol }
            : {}),
          ...(input.showPercentages !== undefined
            ? { showPercentages: input.showPercentages }
            : {}),
          ...(input.compactCategoryCards !== undefined
            ? { compactCategoryCards: input.compactCategoryCards }
            : {}),
        },
      }),
      this.prisma.notificationPreference.update({
        where: { userId },
        data: {
          ...(input.notifications?.enabled !== undefined
            ? { enabled: input.notifications.enabled }
            : {}),
          ...(input.notifications?.notifyOnApproach !== undefined
            ? { notifyOnApproach: input.notifications.notifyOnApproach }
            : {}),
          ...(input.notifications?.notifyOnReach !== undefined
            ? { notifyOnReach: input.notifications.notifyOnReach }
            : {}),
          ...(input.notifications?.notifyOnExceed !== undefined
            ? { notifyOnExceed: input.notifications.notifyOnExceed }
            : {}),
          ...(input.notifications?.defaultWarningThreshold !== undefined
            ? {
                defaultWarningThreshold:
                  input.notifications.defaultWarningThreshold,
              }
            : {}),
        },
      }),
    ]);

    return mapCombined(userPref, notifPref);
  }
}
