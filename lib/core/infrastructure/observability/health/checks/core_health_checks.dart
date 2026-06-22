import '../../../../application/auth/auth_service.dart';
import '../../../../application/auth/models/auth_session.dart';
import '../../../../application/organization_active_context.dart';
import '../health_check.dart';
import '../health_check_result.dart';

/// Verifica se a organização ativa está carregada quando necessário.
class CoreActiveOrganizationHealthCheck implements HealthCheck {
  CoreActiveOrganizationHealthCheck({
    required OrganizationActiveContext activeContext,
    required AuthService authService,
  })  : _activeContext = activeContext,
        _authService = authService;

  final OrganizationActiveContext _activeContext;
  final AuthService _authService;

  @override
  String get name => 'core.active_organization_loaded';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    final session = await _authService.getCurrentSession(
      preserveActiveOrganizationId: _activeContext.activeOrganizationId,
    );
    stopwatch.stop();

    if (session.status != AuthSessionStatus.authenticated) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Organização ativa não exigida — sessão ${session.status.name}.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    final activeId = _activeContext.activeOrganizationId;
    if (activeId == null || activeId.isEmpty) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Sessão autenticada sem organização ativa carregada.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    return HealthCheckResult(
      name: name,
      status: HealthCheckStatus.healthy,
      message: 'Organização ativa carregada ($activeId).',
      timestamp: startedAt.toUtc(),
      duration: stopwatch.elapsed,
    );
  }
}
