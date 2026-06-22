import '../observability/core_audit_action.dart';
import '../observability/core_audit_log_entry.dart';
import '../observability/core_audit_service.dart';
import '../observability/hardyos_logger.dart';
import '../tenant/tenant_query_guard.dart';

/// Helpers de observabilidade para repositories (infraestrutura).
abstract final class RepositoryObservability {
  static String scopedOrganizationId(
    String? organizationId, {
    required String operation,
  }) {
    return TenantQueryGuard.requireOrganizationId(
      organizationId,
      operation: operation,
    );
  }

  static void logQuery({
    required String repository,
    required String operation,
    Map<String, dynamic>? metadata,
  }) {
    HardyOsLogger.info('repository.$repository', operation, metadata);
  }

  static Future<void> audit({
    required CoreAuditActionType action,
    required CoreAuditEntityType entity,
    String? organizationId,
    String? entityId,
    Map<String, dynamic> metadata = const {},
  }) {
    return CoreAuditService.record(
      CoreAuditLogEntry(
        organizationId: organizationId,
        actionType: action,
        entityType: entity,
        entityId: entityId,
        metadata: metadata,
      ),
    );
  }
}
