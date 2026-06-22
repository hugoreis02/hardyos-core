import 'health/health_check_result.dart';

/// Snapshot consolidado de saúde do ecossistema HardyOS.
class EcosystemHealthSnapshot {
  const EcosystemHealthSnapshot({
    required this.results,
    required this.generatedAt,
  });

  final List<HealthCheckResult> results;
  final DateTime generatedAt;

  int get totalChecks => results.length;

  int get healthyCount =>
      results.where((result) => result.status == HealthCheckStatus.healthy).length;

  int get warningCount =>
      results.where((result) => result.status == HealthCheckStatus.warning).length;

  int get criticalCount =>
      results.where((result) => result.status == HealthCheckStatus.critical).length;

  HealthCheckStatus get overallStatus {
    if (criticalCount > 0) return HealthCheckStatus.critical;
    if (warningCount > 0) return HealthCheckStatus.warning;
    return HealthCheckStatus.healthy;
  }
}
