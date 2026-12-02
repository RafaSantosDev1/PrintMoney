import { BudgetRepository } from '../repositories/budget.repository';
import {
  CategoryRepository,
  CreateCategoryInput,
  UpdateCategoryInput,
} from '../repositories/category.repository';
import { NotFoundError } from '../utils/app-error';

export class CategoryService {
  constructor(
    private readonly categoryRepository: CategoryRepository,
    private readonly budgetRepository: BudgetRepository,
  ) {}

  public listCategories(userId: string) {
    return this.categoryRepository.listWithMetrics(userId);
  }

  public async createCategory(userId: string, input: CreateCategoryInput) {
    if (input.budgetId) {
      const budget = await this.budgetRepository.findById(userId, input.budgetId);
      if (!budget) {
        throw new NotFoundError('Budget not found.');
      }
    }

    return this.categoryRepository.create(userId, input);
  }

  public async updateCategory(
    userId: string,
    id: string,
    input: UpdateCategoryInput,
  ) {
    if (input.budgetId) {
      const budget = await this.budgetRepository.findById(userId, input.budgetId);
      if (!budget) {
        throw new NotFoundError('Budget not found.');
      }
    }

    const updated = await this.categoryRepository.update(userId, id, input);
    if (!updated) {
      throw new NotFoundError('Category not found.');
    }
    return updated;
  }

  public async deleteCategory(userId: string, id: string): Promise<void> {
    const deleted = await this.categoryRepository.delete(userId, id);
    if (!deleted) {
      throw new NotFoundError('Category not found.');
    }
  }
}
