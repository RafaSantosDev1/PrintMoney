/// Centralized API endpoint paths and HTTP constants.
class ApiConstants {
  const ApiConstants._();

  static const String healthEndpoint = '/health';

  static const Map<String, String> defaultJsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };
}
