import 'package:print_money/core/constants/api_constants.dart';
import 'package:print_money/core/network/api_client.dart';
import 'package:print_money/data/models/health_status.dart';

/// Low-level service responsible for communicating with backend health routes.
class HealthApiService {
  const HealthApiService(this._apiClient);

  final ApiClient _apiClient;

  Future<HealthStatus> fetchHealthStatus() async {
    final response = await _apiClient.get(ApiConstants.healthEndpoint);
    return HealthStatus.fromJson(response);
  }
}
