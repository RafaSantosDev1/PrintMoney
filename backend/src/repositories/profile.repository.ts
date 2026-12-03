import { PrismaClient, Profile } from '@prisma/client';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface UpdateProfileInput {
  name: string;
  subtitle: string;
  monthlyReferenceDay: number;
  monthlyIncome?: number;
}

export class ProfileRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly bootstrap: UserBootstrapRepository,
  ) {}

  public async getProfile(userId: string): Promise<Profile & { personsCount: number }> {
    await this.bootstrap.ensureUserInitialized(userId);

    const [profile, personsCount] = await Promise.all([
      this.prisma.profile.findUniqueOrThrow({ where: { userId } }),
      this.prisma.person.count({ where: { userId } }),
    ]);

    return { ...profile, personsCount };
  }

  public async updateProfile(
    userId: string,
    input: UpdateProfileInput,
  ): Promise<Profile & { personsCount: number }> {
    await this.bootstrap.ensureUserInitialized(userId);

    const [profile, personsCount] = await Promise.all([
      this.prisma.profile.update({
        where: { userId },
        data: {
          name: input.name,
          subtitle: input.subtitle,
          monthlyReferenceDay: input.monthlyReferenceDay,
          ...(input.monthlyIncome !== undefined
            ? { monthlyIncome: Math.round(input.monthlyIncome * 100) / 100 }
            : {}),
        },
      }),
      this.prisma.person.count({ where: { userId } }),
    ]);

    return { ...profile, personsCount };
  }

  public async deleteUserData(userId: string): Promise<void> {
    await this.bootstrap.deleteAndResetUserData(userId);
  }
}
