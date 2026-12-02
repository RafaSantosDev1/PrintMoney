import { Person, PrismaClient } from '@prisma/client';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface PersonInput {
  name: string;
  role: string;
}

export class PersonRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly bootstrap: UserBootstrapRepository,
  ) {}

  public async listByUser(userId: string): Promise<Person[]> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.person.findMany({
      where: { userId },
      orderBy: { createdAt: 'asc' },
    });
  }

  public async findById(userId: string, id: string): Promise<Person | null> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.person.findFirst({
      where: { id, userId },
    });
  }

  public async create(userId: string, input: PersonInput): Promise<Person> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.person.create({
      data: {
        userId,
        name: input.name,
        role: input.role,
      },
    });
  }

  public async update(
    userId: string,
    id: string,
    input: PersonInput,
  ): Promise<Person | null> {
    const existing = await this.findById(userId, id);
    if (!existing) {
      return null;
    }
    return this.prisma.person.update({
      where: { id },
      data: {
        name: input.name,
        role: input.role,
      },
    });
  }

  public async delete(userId: string, id: string): Promise<boolean> {
    const result = await this.prisma.person.deleteMany({
      where: { id, userId },
    });
    return result.count > 0;
  }

  public async countByUser(userId: string): Promise<number> {
    return this.prisma.person.count({ where: { userId } });
  }
}
