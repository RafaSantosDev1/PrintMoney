import { StatisticsRepository } from '../repositories/statistics.repository';

export class StatisticsService {
  constructor(private readonly statisticsRepository: StatisticsRepository) {}

  public getSummary(userId: string, month?: string) {
    return this.statisticsRepository.getSummary(userId, month);
  }

  public getCategoryBreakdown(userId: string, month?: string) {
    return this.statisticsRepository.getCategoryBreakdown(userId, month);
  }

  public getMonthlyEvolution(userId: string) {
    return this.statisticsRepository.getMonthlyEvolution(userId);
  }
}
