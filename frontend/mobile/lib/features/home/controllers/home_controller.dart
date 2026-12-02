import 'package:flutter/foundation.dart';
import 'package:print_money/core/errors/api_exception.dart';
import 'package:print_money/data/models/health_status.dart';
import 'package:print_money/data/repositories/health_repository.dart';

/// Controller for the starter Home screen.
///
/// Preserves the initial Flutter counter state while exposing an optional
/// connectivity check against the REST backend.
class HomeController extends ChangeNotifier {
  HomeController({required HealthRepository healthRepository})
    : _healthRepository = healthRepository;

  final HealthRepository _healthRepository;

  int _counter = 0;
  bool _isCheckingHealth = false;
  HealthStatus? _healthStatus;
  String? _errorMessage;

  int get counter => _counter;
  bool get isCheckingHealth => _isCheckingHealth;
  HealthStatus? get healthStatus => _healthStatus;
  String? get errorMessage => _errorMessage;

  void incrementCounter() {
    _counter++;
    notifyListeners();
  }

  Future<void> checkBackendHealth() async {
    _isCheckingHealth = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _healthStatus = await _healthRepository.checkBackendHealth();
    } on ApiException catch (error) {
      _healthStatus = null;
      _errorMessage = error.message;
    } catch (_) {
      _healthStatus = null;
      _errorMessage = 'Unexpected error while checking backend status.';
    } finally {
      _isCheckingHealth = false;
      notifyListeners();
    }
  }
}
