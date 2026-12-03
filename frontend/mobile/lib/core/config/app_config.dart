import 'package:flutter/foundation.dart';

/// Application environment and API configuration.
///
/// Pass the API URL at build/run time using `--dart-define`:
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
/// flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api/v1
/// ```
class AppConfig {
  AppConfig({
    required this.apiBaseUrl,
    required this.environment,
    this.requestTimeout = const Duration(seconds: 15),
    this.offlineMode = false,
  }) {
    _validate();
  }

  factory AppConfig.fromEnvironment() {
    const rawBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: _defaultDevApiBaseUrl,
    );
    const rawEnv = String.fromEnvironment(
      'APP_ENV',
      defaultValue: kReleaseMode ? 'production' : 'development',
    );
    const timeoutSeconds = int.fromEnvironment(
      'API_TIMEOUT_SECONDS',
      defaultValue: 15,
    );
    const offlineMode = bool.fromEnvironment(
      'OFFLINE_MODE',
      defaultValue: false,
    );

    return AppConfig(
      apiBaseUrl: rawBaseUrl,
      environment: rawEnv,
      requestTimeout: Duration(seconds: timeoutSeconds),
      offlineMode: offlineMode,
    );
  }

  /// Default local address for development only (never allowed in production).
  static const String _defaultDevApiBaseUrl = 'http://localhost:3000/api';

  final String apiBaseUrl;
  final String environment;
  final Duration requestTimeout;
  final bool offlineMode;

  bool get isProduction => environment.toLowerCase() == 'production';

  void _validate() {
    if (offlineMode) {
      return;
    }

    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw ArgumentError.value(
        apiBaseUrl,
        'apiBaseUrl',
        'API_BASE_URL must be a valid absolute URL (e.g. https://api.example.com/api/v1).',
      );
    }

    if (isProduction && _isLocalHost(uri.host)) {
      throw StateError(
        'API_BASE_URL cannot point to localhost/loopback in production builds. '
        'Pass --dart-define=API_BASE_URL=https://your-api-domain/api/v1.',
      );
    }
  }

  static bool _isLocalHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'localhost' ||
        normalized == '127.0.0.1' ||
        normalized == '0.0.0.0' ||
        normalized == '10.0.2.2' ||
        normalized == '::1';
  }
}
