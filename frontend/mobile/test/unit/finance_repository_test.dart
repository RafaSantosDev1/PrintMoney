import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/network/api_client.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/data/repositories/finance_repository.dart';
import 'package:print_money/data/services/finance_api_service.dart';

void main() {
  group('RemoteFinanceRepository & FinanceApiService', () {
    final config = AppConfig(
      apiBaseUrl: 'http://localhost:3000/api',
      environment: 'development',
    );

    http.Response jsonOk(Object payload, [int status = 200]) {
      return http.Response(
        jsonEncode(payload),
        status,
        headers: const {'content-type': 'application/json; charset=utf-8'},
      );
    }

    test(
      'fetches profile bundle, categories, expenses, and statistics via REST',
      () async {
        final requestedPaths = <String>[];
        final mockHttp = MockClient((request) async {
          requestedPaths.add('${request.method} ${request.url.path}');
          final path = request.url.path;

          if (path == '/api/profile') {
            return jsonOk({
              'success': true,
              'data': {
                'name': 'Rafael',
                'subtitle': 'Orçamento Familiar',
                'monthlyReferenceDay': 5,
              },
            });
          }
          if (path == '/api/persons') {
            return jsonOk({
              'success': true,
              'data': [
                {'id': 'p1', 'name': 'Rafael', 'role': 'Principal'},
              ],
            });
          }
          if (path == '/api/preferences') {
            return jsonOk({
              'success': true,
              'data': {
                'language': 'en',
                'themeMode': 'dark',
                'currencyCode': 'EUR',
                'currencySymbol': '€',
                'showPercentages': true,
                'compactCategoryCards': false,
                'notifications': {
                  'enabled': true,
                  'notifyOnApproach': true,
                  'notifyOnReach': true,
                  'notifyOnExceed': true,
                  'defaultWarningThreshold': 80,
                },
              },
            });
          }
          if (path == '/api/categories') {
            return jsonOk({
              'success': true,
              'data': [
                {
                  'id': 'c1',
                  'slug': 'food',
                  'name': 'Alimentação',
                  'description': 'Supermercado',
                  'icon': 'restaurant',
                  'colorHex': '#20B486',
                  'budgetLimit': 300,
                  'spentAmount': 120,
                  'remainingAmount': 180,
                  'usagePercent': 40,
                  'limitStatus': 'healthy',
                  'warningThresholdPercent': 80,
                  'notificationsEnabled': true,
                  'isDefault': true,
                },
              ],
            });
          }
          if (path == '/api/expenses' && request.method == 'POST') {
            return jsonOk({
              'success': true,
              'data': {
                'id': 'e1',
                'description': 'Compras',
                'amount': 45.5,
                'categoryId': 'c1',
                'date': '2026-12-02T12:00:00.000Z',
                'category': {
                  'name': 'Alimentação',
                  'icon': 'restaurant',
                  'colorHex': '#20B486',
                },
              },
            }, 201);
          }
          if (path == '/api/statistics/summary') {
            return jsonOk({
              'success': true,
              'data': {
                'totalExpenses': 120,
                'expenseCount': 2,
                'generalBudgetLimit': 1000,
                'allocatedCategoryBudgets': 300,
                'effectiveBudgetLimit': 1000,
                'remainingBudget': 880,
                'usagePercent': 12,
                'personsCount': 1,
                'categoriesCount': 1,
              },
            });
          }

          return jsonOk({'success': true, 'data': []});
        });

        final apiClient = ApiClient(config: config, httpClient: mockHttp);
        final repo = RemoteFinanceRepository(FinanceApiService(apiClient));

        final profile = await repo.loadProfileBundle();
        expect(profile.name, 'Rafael');
        expect(profile.preferences.languageCode, 'en');
        expect(profile.preferences.themeMode, ThemeMode.dark);
        expect(profile.members.length, 1);

        final categories = await repo.getCategories();
        expect(categories.single.spentAmount, 120);

        final createdExpense = await repo.createExpense(
          description: 'Compras',
          amount: 45.5,
          categoryId: 'c1',
          date: DateTime(2026, 12, 2),
        );
        expect(createdExpense.id, 'e1');
        expect(createdExpense.amount, 45.5);

        final summary = await repo.getStatisticsSummary();
        expect(summary.totalExpenses, 120);
        expect(summary.remainingBudget, 880);

        final savedPrefs = await repo.updatePreferences(
          const AppPreferences(languageCode: 'en', themeMode: ThemeMode.dark),
        );
        expect(savedPrefs.themeMode, ThemeMode.dark);

        expect(
          requestedPaths,
          containsAll([
            'GET /api/profile',
            'GET /api/persons',
            'GET /api/preferences',
            'GET /api/categories',
            'POST /api/expenses',
            'GET /api/statistics/summary',
            'PUT /api/preferences',
          ]),
        );
      },
    );
  });
}
