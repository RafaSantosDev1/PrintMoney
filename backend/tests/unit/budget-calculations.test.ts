import { describe, expect, it } from 'vitest';
import { calculateCategoryBudgetMetrics } from '../../src/utils/budget-calculations';

describe('calculateCategoryBudgetMetrics', () => {
  it('returns unconfigured when budgetLimit is 0', () => {
    const result = calculateCategoryBudgetMetrics(0, 25, 80);

    expect(result.limitStatus).toBe('unconfigured');
    expect(result.spentAmount).toBe(25);
    expect(result.remainingAmount).toBe(-25);
    expect(result.usagePercent).toBe(0);
  });

  it('returns healthy when spending is below warning threshold', () => {
    const result = calculateCategoryBudgetMetrics(200, 100, 80);

    expect(result.limitStatus).toBe('healthy');
    expect(result.remainingAmount).toBe(100);
    expect(result.usagePercent).toBe(50);
  });

  it('returns approaching when spending reaches or exceeds warning threshold', () => {
    const result = calculateCategoryBudgetMetrics(200, 160, 80);

    expect(result.limitStatus).toBe('approaching');
    expect(result.remainingAmount).toBe(40);
    expect(result.usagePercent).toBe(80);
  });

  it('returns reached when spending equals the budget limit', () => {
    const result = calculateCategoryBudgetMetrics(200, 200, 80);

    expect(result.limitStatus).toBe('reached');
    expect(result.remainingAmount).toBe(0);
    expect(result.usagePercent).toBe(100);
  });

  it('returns exceeded when spending surpasses the budget limit', () => {
    const result = calculateCategoryBudgetMetrics(200, 245.5, 80);

    expect(result.limitStatus).toBe('exceeded');
    expect(result.remainingAmount).toBe(-45.5);
    expect(result.usagePercent).toBe(123);
  });
});
