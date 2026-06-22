import '../../application/auth/auth_service.dart';
import '../../modules/module_registry.dart';
import '../../modules/module_status.dart';
import 'ecosystem_health_snapshot.dart';
import 'error_registry.dart';
import 'health/health_check_service.dart';
import 'observability_timeline.dart';

/// Métricas básicas de leitura do ecossistema HardyOS.
class EcosystemMetrics {
  const EcosystemMetrics({
    required this.authenticatedUsers,
    required this.loadedOrganizations,
    required this.activeModules,
    required this.healthCheckCount,
    required this.registeredErrorCount,
    required this.timelineEventCount,
    required this.generatedAt,
  });

  final int authenticatedUsers;
  final int loadedOrganizations;
  final int activeModules;
  final int healthCheckCount;
  final int registeredErrorCount;
  final int timelineEventCount;
  final DateTime generatedAt;
}

/// Coletor assíncrono de métricas do ecossistema.
class EcosystemMetricsCollector {
  EcosystemMetricsCollector({
    required AuthService authService,
    required HealthCheckService healthCheckService,
    required ErrorRegistry errorRegistry,
    required ObservabilityTimeline timeline,
  })  : _authService = authService,
        _healthCheckService = healthCheckService,
        _errorRegistry = errorRegistry,
        _timeline = timeline;

  final AuthService _authService;
  final HealthCheckService _healthCheckService;
  final ErrorRegistry _errorRegistry;
  final ObservabilityTimeline _timeline;

  Future<EcosystemMetrics> collect({
    EcosystemHealthSnapshot? latestHealthSnapshot,
  }) async {
    final session = await _authService.getCurrentSession();

    return EcosystemMetrics(
      authenticatedUsers: session.isAuthenticated ? 1 : 0,
      loadedOrganizations: session.availableOrganizations.length,
      activeModules: ModuleRegistry.ecosystemMonitoredModules
          .where((module) => module.status == ModuleStatus.active)
          .length,
      healthCheckCount: latestHealthSnapshot?.totalChecks ??
          _healthCheckService.checks.length,
      registeredErrorCount: _errorRegistry.totalRecorded,
      timelineEventCount: _timeline.length,
      generatedAt: DateTime.now().toUtc(),
    );
  }
}
