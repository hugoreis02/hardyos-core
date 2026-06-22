import '../hardyos_logger.dart';
import '../observability_event.dart';
import '../observability_timeline.dart';
import 'health_check.dart';
import 'health_check_result.dart';

/// Executa verificações de saúde de forma padronizada e isolada.
class HealthCheckService {
  HealthCheckService({
    required List<HealthCheck> checks,
    ObservabilityTimeline? timeline,
  })  : _checks = List.unmodifiable(checks),
        _timeline = timeline;

  final List<HealthCheck> _checks;
  final ObservabilityTimeline? _timeline;

  List<HealthCheck> get checks => _checks;

  /// Executa todos os checks. Falha em um não interrompe os demais.
  Future<List<HealthCheckResult>> runAll() async {
    final results = <HealthCheckResult>[];

    for (final check in _checks) {
      final startedAt = DateTime.now();
      final stopwatch = Stopwatch()..start();

      try {
        final result = await check.run();
        results.add(result);

        if (result.isCritical || result.isWarning) {
          _timeline?.record(
            ObservabilityEvent(
              type: ObservabilityEventType.healthCheckFailure,
              message: result.message,
              origin: check.name,
              metadata: {
                'status': result.status.name,
                'durationMs': result.duration.inMilliseconds,
              },
            ),
          );
        }
      } catch (error, stackTrace) {
        stopwatch.stop();
        final result = HealthCheckResult(
          name: check.name,
          status: HealthCheckStatus.critical,
          message: 'Exceção durante verificação: $error',
          timestamp: startedAt.toUtc(),
          duration: stopwatch.elapsed,
        );
        results.add(result);

        HardyOsLogger.error(
          'health.check',
          'Falha ao executar ${check.name}',
          {
            'error': error.toString(),
            'stackTrace': stackTrace.toString(),
          },
        );

        _timeline?.record(
          ObservabilityEvent(
            type: ObservabilityEventType.healthCheckFailure,
            message: result.message,
            origin: check.name,
            metadata: {'status': HealthCheckStatus.critical.name},
          ),
        );
      }
    }

    return results;
  }
}
