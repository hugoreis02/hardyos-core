import '../infrastructure/observability/core_audit_service.dart';
import '../infrastructure/observability/hardyos_logger.dart';
import '../infrastructure/tenant/tenant_query_guard.dart';
import 'ecosystem_observability_bootstrap.dart';
import 'organization_active_context.dart';

/// Serviços de produção do Core (Fase 6.6).
abstract final class CoreProductionBootstrap {
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static Future<void> initialize({required bool useSupabase}) async {
    if (_initialized) return;

    CoreAuditService.initialize(useSupabase: useSupabase);
    EcosystemObservabilityBootstrap.initialize();
    HardyOsLogger.info(
      'production',
      'Core production services initialized',
      {'useSupabase': useSupabase},
    );

    _initialized = true;
  }

  static void bindActiveContext(OrganizationActiveContext activeContext) {
    TenantQueryGuard.bind(activeContext: activeContext);
  }
}
