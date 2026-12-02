import 'package:print_money/data/models/health_status.dart';
import 'package:print_money/data/services/health_api_service.dart';

/// Contract for querying backend availability without coupling UI to HTTP details.
abstract interface class HealthRepository {
  Future<HealthStatus> checkBackendHealth();
}

/// REST API implementation of [HealthRepository].
class RemoteHealthRepository implements HealthRepository {
  const RemoteHealthRepository(this._service);

  final HealthApiService _service;

  @override
  Future<HealthStatus> checkBackendHealth() {
    return _service.fetchHealthStatus();
  }
}
