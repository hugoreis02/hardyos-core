import '../../../../application/auth/auth_service.dart';
import '../../../../application/auth/models/auth_session.dart';
import '../../../../application/organization_active_context.dart';
import '../../../tenant/session_organization_registry.dart';
import '../health_check.dart';
import '../health_check_result.dart';

/// Verifica consistência do [OrganizationActiveContext].
class MultiTenantActiveContextHealthCheck implements HealthCheck {
  MultiTenantActiveContextHealthCheck({
    required OrganizationActiveContext activeContext,
    required AuthService authService,
  })  : _activeContext = activeContext,
        _authService = authService;

  final OrganizationActiveContext _activeContext;
  final AuthService _authService;

  @override
  String get name => 'multi_tenant.active_context_consistent';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    final session = await _authService.getCurrentSession(
      preserveActiveOrganizationId: _activeContext.activeOrganizationId,
    );
    final activeId = _activeContext.activeOrganizationId;
    stopwatch.stop();

    if (session.status != AuthSessionStatus.authenticated) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.healthy,
        message: 'Contexto ativo consistente para sessão não autenticada.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (activeId == null) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Sessão autenticada sem organizationId no contexto ativo.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (session.activeOrganizationId != activeId) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message:
            'Divergência entre sessão ($activeId) e contexto (${session.activeOrganizationId}).',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    return HealthCheckResult(
      name: name,
      status: HealthCheckStatus.healthy,
      message: 'OrganizationActiveContext consistente com a sessão.',
      timestamp: startedAt.toUtc(),
      duration: stopwatch.elapsed,
    );
  }
}

/// Verifica consistência do [SessionOrganizationRegistry].
class MultiTenantRegistryHealthCheck implements HealthCheck {
  MultiTenantRegistryHealthCheck({
    required OrganizationActiveContext activeContext,
    required AuthService authService,
  })  : _activeContext = activeContext,
        _authService = authService;

  final OrganizationActiveContext _activeContext;
  final AuthService _authService;

  @override
  String get name => 'multi_tenant.session_registry_consistent';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    final session = await _authService.getCurrentSession(
      preserveActiveOrganizationId: _activeContext.activeOrganizationId,
    );
    final allowed = SessionOrganizationRegistry.allowedOrganizationIds;
    final activeId = _activeContext.activeOrganizationId;
    stopwatch.stop();

    if (!session.isAuthenticated) {
      if (allowed.isEmpty && activeId == null) {
        return HealthCheckResult(
          name: name,
          status: HealthCheckStatus.healthy,
          message: 'Registry vazio — sessão não autenticada.',
          timestamp: startedAt.toUtc(),
          duration: stopwatch.elapsed,
        );
      }

      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Registry ou contexto ativo residual após logout.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (session.hasOrganizationAccess && allowed.isEmpty) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Registry vazio para sessão com acesso organizacional.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (activeId != null &&
        allowed.isNotEmpty &&
        !SessionOrganizationRegistry.isAllowed(activeId)) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Organização ativa ($activeId) fora do registry de sessão.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    return HealthCheckResult(
      name: name,
      status: HealthCheckStatus.healthy,
      message:
          'SessionOrganizationRegistry consistente (${allowed.length} org(s)).',
      timestamp: startedAt.toUtc(),
      duration: stopwatch.elapsed,
    );
  }
}
