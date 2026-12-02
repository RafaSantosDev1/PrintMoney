/// Centralized API endpoint paths and HTTP constants.
class ApiConstants {
  const ApiConstants._();

  static const String healthEndpoint = '/health';
  static const String profileEndpoint = '/profile';
  static const String profileDataEndpoint = '/profile/data';
  static const String personsEndpoint = '/persons';
  static const String categoriesEndpoint = '/categories';
  static const String budgetsEndpoint = '/budgets';
  static const String expensesEndpoint = '/expenses';
  static const String preferencesEndpoint = '/preferences';
  static const String statisticsSummaryEndpoint = '/statistics/summary';
  static const String statisticsCategoriesEndpoint = '/statistics/categories';
  static const String statisticsMonthlyEndpoint = '/statistics/monthly';

  static const Map<String, String> defaultJsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };
}
