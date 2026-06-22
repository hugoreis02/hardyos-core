import 'ecosystem_health_service.dart';
import 'ecosystem_health_snapshot.dart';
import 'ecosystem_metrics.dart';
import 'error_registry.dart';
import 'observability_event.dart';
import 'observability_timeline.dart';

/// Diagnóstico consolidado do ecossistema HardyOS.
class EcosystemDiagnosticReport {
  const EcosystemDiagnosticReport({
    required this.healthSnapshot,
    required this.metrics,
    required this.recentEvents,
    required this.topErrors,
    required this.generatedAt,
  });

  final EcosystemHealthSnapshot healthSnapshot;
  final EcosystemMetrics metrics;
  final List<ObservabilityEvent> recentEvents;
  final List<ErrorRegistryEntry> topErrors;
  final DateTime generatedAt;
}

/// Serviço de diagnóstico operacional — preparação para Central de Operações.
class EcosystemDiagnosticService {
  EcosystemDiagnosticService({
    required EcosystemHealthService healthService,
    required EcosystemMetricsCollector metricsCollector,
    required ObservabilityTimeline timeline,
    required ErrorRegistry errorRegistry,
  })  : _healthService = healthService,
        _metricsCollector = metricsCollector,
        _timeline = timeline,
        _errorRegistry = errorRegistry;

  final EcosystemHealthService _healthService;
  final EcosystemMetricsCollector _metricsCollector;
  final ObservabilityTimeline _timeline;
  final ErrorRegistry _errorRegistry;

  Future<EcosystemDiagnosticReport> runDiagnostic() async {
    final healthSnapshot = await _healthService.collectSnapshot();
    final metrics = await _metricsCollector.collect(
      latestHealthSnapshot: healthSnapshot,
    );

    return EcosystemDiagnosticReport(
      healthSnapshot: healthSnapshot,
      metrics: metrics,
      recentEvents: _timeline.recent(limit: 25),
      topErrors: _errorRegistry.topByFrequency(limit: 10),
      generatedAt: DateTime.now().toUtc(),
    );
  }
}
