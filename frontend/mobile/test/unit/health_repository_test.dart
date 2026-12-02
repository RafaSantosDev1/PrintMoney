import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/network/api_client.dart';
import 'package:print_money/data/repositories/health_repository.dart';
import 'package:print_money/data/services/health_api_service.dart';

void main() {
  test('RemoteHealthRepository parses backend health response', () async {
    final mockHttp = MockClient((request) async {
      expect(request.url.path, '/api/v1/health');
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'status': 'ok',
            'service': 'print-money-api',
            'environment': 'test',
            'database': {'status': 'up', 'engine': 'in-memory'},
            'timestamp': '2026-12-02T14:00:00.000Z',
          },
        }),
        200,
      );
    });

    final client = ApiClient(
      config: AppConfig(
        apiBaseUrl: 'https://api.example.com/api/v1',
        environment: 'development',
      ),
      httpClient: mockHttp,
    );

    final repository = RemoteHealthRepository(HealthApiService(client));
    final status = await repository.checkBackendHealth();

    expect(status.isHealthy, isTrue);
    expect(status.service, 'print-money-api');
    expect(status.databaseStatus, 'up');
    expect(status.environment, 'test');
  });
}
