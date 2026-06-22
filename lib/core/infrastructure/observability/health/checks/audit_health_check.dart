import '../../../../application/core_production_bootstrap.dart';
import '../health_check.dart';
import '../health_check_result.dart';

/// Verifica disponibilidade do serviço de auditoria do Core.
class AuditServiceHealthCheck implements HealthCheck {
  @override
  String get name => 'audit.service_available';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();
    stopwatch.stop();

    if (!CoreProductionBootstrap.isInitialized) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'CoreAuditService não inicializado.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    return HealthCheckResult(
      name: name,
      status: HealthCheckStatus.healthy,
      message: 'CoreAuditService disponível.',
      timestamp: startedAt.toUtc(),
      duration: stopwatch.elapsed,
    );
  }
}
