import 'ecosystem_health_snapshot.dart';
import 'health/health_check_service.dart';

/// Serviço de saúde consolidada do ecossistema HardyOS.
class EcosystemHealthService {
  EcosystemHealthService({required HealthCheckService healthCheckService})
      : _healthCheckService = healthCheckService;

  final HealthCheckService _healthCheckService;

  Future<EcosystemHealthSnapshot> collectSnapshot() async {
    final results = await _healthCheckService.runAll();
    return EcosystemHealthSnapshot(
      results: results,
      generatedAt: DateTime.now().toUtc(),
    );
  }
}
