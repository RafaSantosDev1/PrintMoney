export type BudgetLimitStatus =
  | 'unconfigured'
  | 'healthy'
  | 'approaching'
  | 'reached'
  | 'exceeded';

export interface CategoryBudgetMetrics {
  spentAmount: number;
  remainingAmount: number;
  usagePercent: number;
  limitStatus: BudgetLimitStatus;
}

function roundMoney(value: number): number {
  return Math.round(value * 100) / 100;
}

/**
 * Pure calculation for category budget usage and limit alert status.
 */
export function calculateCategoryBudgetMetrics(
  budgetLimit: number,
  spentAmount: number,
  warningThresholdPercent: number,
): CategoryBudgetMetrics {
  const safeLimit = Math.max(0, roundMoney(budgetLimit));
  const safeSpent = Math.max(0, roundMoney(spentAmount));
  const remainingAmount = roundMoney(safeLimit - safeSpent);

  if (safeLimit <= 0) {
    return {
      spentAmount: safeSpent,
      remainingAmount: safeSpent > 0 ? roundMoney(-safeSpent) : 0,
      usagePercent: 0,
      limitStatus: 'unconfigured',
    };
  }

  const ratio = safeSpent / safeLimit;
  const usagePercent = Math.round(ratio * 100);

  let limitStatus: BudgetLimitStatus;
  if (safeSpent > safeLimit) {
    limitStatus = 'exceeded';
  } else if (safeSpent === safeLimit) {
    limitStatus = 'reached';
  } else if (ratio * 100 >= warningThresholdPercent) {
    limitStatus = 'approaching';
  } else {
    limitStatus = 'healthy';
  }

  return {
    spentAmount: safeSpent,
    remainingAmount,
    usagePercent,
    limitStatus,
  };
}
