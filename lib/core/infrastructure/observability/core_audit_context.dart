import 'core_audit_log_entry.dart';

/// Contexto do ator para auditoria (infraestrutura).
abstract final class CoreAuditContext {
  static String? actorUserId;

  static void setActorUserId(String? userId) {
    actorUserId = userId;
  }
}

CoreAuditLogEntry withActor(CoreAuditLogEntry entry) {
  if (entry.actorUserId != null) return entry;
  return CoreAuditLogEntry(
    organizationId: entry.organizationId,
    actorUserId: CoreAuditContext.actorUserId,
    actionType: entry.actionType,
    entityType: entry.entityType,
    entityId: entry.entityId,
    metadata: entry.metadata,
    timestamp: entry.timestamp,
  );
}
