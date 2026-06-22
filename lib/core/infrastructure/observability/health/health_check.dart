import 'health_check_result.dart';

/// Contrato de verificação interna de saúde do ecossistema HardyOS.
abstract class HealthCheck {
  String get name;

  Future<HealthCheckResult> run();
}
