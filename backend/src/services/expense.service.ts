import { CategoryRepository } from '../repositories/category.repository';
import {
  CreateExpenseInput,
  ExpenseFilters,
  ExpenseRepository,
  UpdateExpenseInput,
} from '../repositories/expense.repository';
import { PersonRepository } from '../repositories/person.repository';
import { NotFoundError } from '../utils/app-error';

export class ExpenseService {
  constructor(
    private readonly expenseRepository: ExpenseRepository,
    private readonly categoryRepository: CategoryRepository,
    private readonly personRepository: PersonRepository,
  ) {}

  public listExpenses(userId: string, filters: ExpenseFilters = {}) {
    return this.expenseRepository.listByUser(userId, filters);
  }

  public async createExpense(userId: string, input: CreateExpenseInput) {
    const category = await this.categoryRepository.findById(
      userId,
      input.categoryId,
    );
    if (!category) {
      throw new NotFoundError('Category not found.');
    }

    if (input.personId) {
      const person = await this.personRepository.findById(userId, input.personId);
      if (!person) {
        throw new NotFoundError('Person not found.');
      }
    }

    return this.expenseRepository.create(userId, input);
  }

  public async updateExpense(
    userId: string,
    id: string,
    input: UpdateExpenseInput,
  ) {
    if (input.categoryId) {
      const category = await this.categoryRepository.findById(
        userId,
        input.categoryId,
      );
      if (!category) {
        throw new NotFoundError('Category not found.');
      }
    }

    if (input.personId) {
      const person = await this.personRepository.findById(userId, input.personId);
      if (!person) {
        throw new NotFoundError('Person not found.');
      }
    }

    const updated = await this.expenseRepository.update(userId, id, input);
    if (!updated) {
      throw new NotFoundError('Expense not found.');
    }
    return updated;
  }

  public async deleteExpense(userId: string, id: string): Promise<void> {
    const deleted = await this.expenseRepository.delete(userId, id);
    if (!deleted) {
      throw new NotFoundError('Expense not found.');
    }
  }
}
