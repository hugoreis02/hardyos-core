import '../../application/organization_active_context.dart';
import '../observability/hardyos_logger.dart';
import '../observability/observability_hooks.dart';
import 'tenant_context_exception.dart';

/// Validação centralizada de organization_id em queries do Core.
abstract final class TenantQueryGuard {
  static OrganizationActiveContext? _activeContext;

  static void bind({
    OrganizationActiveContext? activeContext,
  }) {
    _activeContext = activeContext;
  }

  /// Exige organization_id válido para operações escopadas.
  static String requireOrganizationId(
    String? organizationId, {
    required String operation,
  }) {
    if (organizationId == null || organizationId.trim().isEmpty) {
      HardyOsLogger.error(
        'tenant.guard',
        'Query sem organization_id',
        {'operation': operation},
      );
      throw TenantContextException(
        'Operação "$operation" exige organization_id válido.',
      );
    }

    final normalized = organizationId.trim();
    _assertMatchesActiveContext(normalized, operation);
    return normalized;
  }

  /// Valida coerência com organização ativa quando definida.
  static void assertOrganizationScope(
    String organizationId, {
    required String operation,
  }) {
    requireOrganizationId(organizationId, operation: operation);
  }

  /// Registra consultas globais (ex.: resolução pós-auth).
  static void logGlobalRead({
    required String operation,
    Map<String, dynamic>? metadata,
  }) {
    HardyOsLogger.warn(
      'tenant.guard',
      'Leitura global autorizada',
      {
        'operation': operation,
        ...?metadata,
      },
    );
  }

  static void _assertMatchesActiveContext(
    String organizationId,
    String operation,
  ) {
    final activeId = _activeContext?.activeOrganizationId;
    if (activeId == null || activeId == organizationId) return;

    HardyOsLogger.warn(
      'tenant.guard',
      'organization_id diverge do contexto ativo',
      {
        'operation': operation,
        'requestedOrganizationId': organizationId,
        'activeOrganizationId': activeId,
      },
    );
    ObservabilityHooks.recordRepositoryError?.call(
      origin: 'tenant.guard',
      message:
          'organization_id diverge do contexto ativo ($operation): $organizationId vs $activeId',
      type: 'tenant_context_mismatch',
    );
  }
}
