import 'core_audit_action.dart';

/// Registro de auditoria do Core (infraestrutura — não é entidade de domínio).
class CoreAuditLogEntry {
  const CoreAuditLogEntry({
    this.organizationId,
    this.actorUserId,
    required this.actionType,
    required this.entityType,
    this.entityId,
    this.metadata = const {},
    this.timestamp,
  });

  final String? organizationId;
  final String? actorUserId;
  final CoreAuditActionType actionType;
  final CoreAuditEntityType entityType;
  final String? entityId;
  final Map<String, dynamic> metadata;
  final DateTime? timestamp;

  Map<String, dynamic> toJson() {
    return {
      if (organizationId != null) 'organization_id': organizationId,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      'action_type': actionType.value,
      'entity_type': entityType.value,
      if (entityId != null) 'entity_id': entityId,
      'metadata': metadata,
    };
  }
}
