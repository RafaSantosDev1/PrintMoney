import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('accepts localhost in development environment', () {
      final config = AppConfig(
        apiBaseUrl: 'http://localhost:3000/api/v1',
        environment: 'development',
      );

      expect(config.apiBaseUrl, 'http://localhost:3000/api/v1');
      expect(config.isProduction, isFalse);
    });

    test('accepts HTTPS public URL in production environment', () {
      final config = AppConfig(
        apiBaseUrl: 'https://api.printmoney.app/api/v1',
        environment: 'production',
      );

      expect(config.isProduction, isTrue);
    });

    test('rejects localhost URL in production environment', () {
      expect(
        () => AppConfig(
          apiBaseUrl: 'http://localhost:3000/api/v1',
          environment: 'production',
        ),
        throwsStateError,
      );
    });

    test('rejects invalid API base URL', () {
      expect(
        () => AppConfig(
          apiBaseUrl: 'not-a-valid-url',
          environment: 'development',
        ),
        throwsArgumentError,
      );
    });
  });
}
