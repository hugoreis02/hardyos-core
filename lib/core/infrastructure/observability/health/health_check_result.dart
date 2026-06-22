/// Status de uma verificação de saúde interna.
enum HealthCheckStatus {
  healthy,
  warning,
  critical,
}

/// Resultado padronizado de um health check HardyOS.
class HealthCheckResult {
  const HealthCheckResult({
    required this.name,
    required this.status,
    required this.message,
    required this.timestamp,
    required this.duration,
  });

  final String name;
  final HealthCheckStatus status;
  final String message;
  final DateTime timestamp;
  final Duration duration;

  bool get isHealthy => status == HealthCheckStatus.healthy;
  bool get isWarning => status == HealthCheckStatus.warning;
  bool get isCritical => status == HealthCheckStatus.critical;
}
