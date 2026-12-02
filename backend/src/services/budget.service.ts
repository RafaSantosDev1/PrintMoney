import {
  BudgetRepository,
  CreateBudgetInput,
  UpdateBudgetInput,
} from '../repositories/budget.repository';
import { ConflictError, NotFoundError } from '../utils/app-error';

export class BudgetService {
  constructor(private readonly budgetRepository: BudgetRepository) {}

  public listBudgets(userId: string) {
    return this.budgetRepository.listByUser(userId);
  }

  public async createBudget(userId: string, input: CreateBudgetInput) {
    const existing = await this.budgetRepository.findByMonth(userId, input.month);
    if (existing) {
      throw new ConflictError(
        `A budget for period "${input.month}" already exists.`,
      );
    }

    return this.budgetRepository.create(userId, input);
  }

  public async updateBudget(
    userId: string,
    id: string,
    input: UpdateBudgetInput,
  ) {
    const updated = await this.budgetRepository.update(userId, id, input);
    if (!updated) {
      throw new NotFoundError('Budget not found.');
    }
    return updated;
  }
}
