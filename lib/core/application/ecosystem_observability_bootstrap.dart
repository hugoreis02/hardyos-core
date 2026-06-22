import 'dart:async';

import 'package:flutter/foundation.dart';

import '../infrastructure/auth/auth_credentials.dart';
import '../infrastructure/observability/ecosystem_diagnostic_service.dart';
import '../infrastructure/observability/ecosystem_health_service.dart';
import '../infrastructure/observability/ecosystem_metrics.dart';
import '../infrastructure/observability/error_registry.dart';
import '../infrastructure/observability/hardyos_logger.dart';
import '../infrastructure/observability/observability_hooks.dart';
import '../infrastructure/observability/health/checks/audit_health_check.dart';
import '../infrastructure/observability/health/checks/auth_health_checks.dart';
import '../infrastructure/observability/health/checks/core_health_checks.dart';
import '../infrastructure/observability/health/checks/multi_tenant_health_checks.dart';
import '../infrastructure/observability/health/checks/supabase_health_check.dart';
import '../infrastructure/observability/health/health_check_service.dart';
import '../infrastructure/observability/observability_event.dart';
import '../infrastructure/observability/observability_timeline.dart';
import 'observability_runtime_context.dart';
import 'organization_active_context.dart';

/// Bootstrap da observabilidade operacional (Fase 6.7).
abstract final class EcosystemObservabilityBootstrap {
  static ObservabilityTimeline? _timeline;
  static ErrorRegistry? _errorRegistry;
  static HealthCheckService? _healthCheckService;
  static EcosystemHealthService? _healthService;
  static EcosystemMetricsCollector? _metricsCollector;
  static EcosystemDiagnosticService? _diagnosticService;

  static StreamSubscription<AuthCredentials?>? _authSubscription;
  static OrganizationActiveContext? _boundActiveContext;
  static VoidCallback? _activeContextListener;
  static String? _lastActiveOrganizationId;
  static bool _wasAuthenticated = false;

  static bool get isInitialized => _timeline != null;

  static bool get isRuntimeBound => _healthCheckService != null;

  static ObservabilityTimeline get timeline {
    _ensureInitialized();
    return _timeline!;
  }

  static ErrorRegistry get errorRegistry {
    _ensureInitialized();
    return _errorRegistry!;
  }

  static EcosystemDiagnosticService get diagnosticService {
    _ensureRuntimeBound();
    return _diagnosticService!;
  }

  static void initialize() {
    if (isInitialized) return;

    _timeline = ObservabilityTimeline(maxEvents: 500);
    _errorRegistry = ErrorRegistry();

    ObservabilityHooks.recordRepositoryError = recordRepositoryError;
    ObservabilityHooks.recordContextInconsistency = ({
      required origin,
      required message,
      metadata,
    }) {
      recordRepositoryError(
        origin: origin,
        message: message,
        type: 'context_inconsistency',
      );
    };

    HardyOsLogger.info(
      'observability',
      'Ecosystem observability initialized',
    );
  }

  static void bindRuntime(ObservabilityRuntimeContext context) {
    _ensureInitialized();
    _disposeRuntimeListeners();

    _healthCheckService = HealthCheckService(
      checks: [
        AuthSessionHealthCheck(authService: context.authService),
        AuthConnectionHealthCheck(authDatasource: context.authDatasource),
        AuthMembershipHealthCheck(authService: context.authService),
        SupabaseClientHealthCheck(),
        SupabaseCommunicationHealthCheck(),
        CoreActiveOrganizationHealthCheck(
          activeContext: context.activeContext,
          authService: context.authService,
        ),
        MultiTenantActiveContextHealthCheck(
          activeContext: context.activeContext,
          authService: context.authService,
        ),
        MultiTenantRegistryHealthCheck(
          activeContext: context.activeContext,
          authService: context.authService,
        ),
        AuditServiceHealthCheck(),
      ],
      timeline: _timeline,
    );

    _healthService = EcosystemHealthService(
      healthCheckService: _healthCheckService!,
    );

    _metricsCollector = EcosystemMetricsCollector(
      authService: context.authService,
      healthCheckService: _healthCheckService!,
      errorRegistry: _errorRegistry!,
      timeline: _timeline!,
    );

    _diagnosticService = EcosystemDiagnosticService(
      healthService: _healthService!,
      metricsCollector: _metricsCollector!,
      timeline: _timeline!,
      errorRegistry: _errorRegistry!,
    );

    _boundActiveContext = context.activeContext;
    _lastActiveOrganizationId = context.activeContext.activeOrganizationId;

    context.authService.getCurrentSession().then((session) {
      _wasAuthenticated = session.isAuthenticated;
    });

    _authSubscription = context.authService.authStateChanges.listen(
      (credentials) {
        final isAuthenticated = credentials != null;
        if (isAuthenticated && !_wasAuthenticated) {
          timeline.record(
            ObservabilityEvent(
              type: ObservabilityEventType.authLogin,
              message: 'Login detectado na sessão.',
              origin: 'auth.session',
              metadata: {'email': credentials.email},
            ),
          );
        } else if (!isAuthenticated && _wasAuthenticated) {
          timeline.record(
            ObservabilityEvent(
              type: ObservabilityEventType.authLogout,
              message: 'Logout detectado na sessão.',
              origin: 'auth.session',
            ),
          );
        }
        _wasAuthenticated = isAuthenticated;
      },
    );

    _activeContextListener = () {
      final current = context.activeContext.activeOrganizationId;
      if (current == _lastActiveOrganizationId) return;

      timeline.record(
        ObservabilityEvent(
          type: ObservabilityEventType.organizationChanged,
          message: 'Organização ativa alterada.',
          origin: 'context.active_organization',
          metadata: {
            'previousOrganizationId': _lastActiveOrganizationId,
            'activeOrganizationId': current,
          },
        ),
      );
      _lastActiveOrganizationId = current;
    };
    context.activeContext.addListener(_activeContextListener!);
  }

  static void recordSystemStart() {
    _ensureInitialized();
    timeline.record(
      ObservabilityEvent(
        type: ObservabilityEventType.systemStart,
        message: 'HardyOS ecosystem started.',
        origin: 'bootstrap',
      ),
    );
  }

  static void recordRepositoryError({
    required String origin,
    required String message,
    String type = 'repository_error',
  }) {
    _ensureInitialized();
    errorRegistry.record(type: type, origin: origin, message: message);
    timeline.record(
      ObservabilityEvent(
        type: ObservabilityEventType.repositoryError,
        message: message,
        origin: origin,
        metadata: {'errorType': type},
      ),
    );
  }

  static void dispose() {
    ObservabilityHooks.recordRepositoryError = null;
    ObservabilityHooks.recordContextInconsistency = null;
    if (_boundActiveContext != null && _activeContextListener != null) {
      _boundActiveContext!.removeListener(_activeContextListener!);
    }
    _boundActiveContext = null;
    _disposeRuntimeListeners();
  }

  static void _disposeRuntimeListeners() {
    _authSubscription?.cancel();
    _authSubscription = null;
    _activeContextListener = null;
  }

  static void _ensureInitialized() {
    if (!isInitialized) {
      throw StateError(
        'EcosystemObservabilityBootstrap não inicializado. '
        'Chame initialize() no bootstrap.',
      );
    }
  }

  static void _ensureRuntimeBound() {
    _ensureInitialized();
    if (!isRuntimeBound) {
      throw StateError(
        'Observability runtime não vinculado. '
        'Chame bindRuntime() após criar os contexts.',
      );
    }
  }
}
