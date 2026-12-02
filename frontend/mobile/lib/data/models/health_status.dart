/// Represents the Backend health status returned by `GET /api/v1/health`.
class HealthStatus {
  const HealthStatus({
    required this.status,
    required this.service,
    required this.environment,
    required this.databaseStatus,
    required this.timestamp,
  });

  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final database = data['database'] is Map<String, dynamic>
        ? data['database'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return HealthStatus(
      status: (data['status'] as String?) ?? 'unknown',
      service: (data['service'] as String?) ?? 'print-money-api',
      environment: (data['environment'] as String?) ?? 'unknown',
      databaseStatus: (database['status'] as String?) ?? 'unknown',
      timestamp:
          DateTime.tryParse((data['timestamp'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  final String status;
  final String service;
  final String environment;
  final String databaseStatus;
  final DateTime timestamp;

  bool get isHealthy => status.toLowerCase() == 'ok';
}
