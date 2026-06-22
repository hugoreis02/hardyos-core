import 'package:flutter/foundation.dart';

import '../infrastructure/observability/core_audit_action.dart';
import '../infrastructure/observability/core_audit_log_entry.dart';
import '../infrastructure/observability/core_audit_service.dart';
import '../infrastructure/observability/hardyos_logger.dart';
import '../infrastructure/tenant/multi_tenant_integrity.dart';
import '../infrastructure/tenant/session_organization_registry.dart';

/// Contexto de organização ativa da sessão HardyOS.
///
/// Fornece o [organizationId] global para queries multi-tenant do Core.
class OrganizationActiveContext extends ChangeNotifier {
  String? _activeOrganizationId;

  String? get activeOrganizationId => _activeOrganizationId;

  /// Alias semântico para repositórios e datasources.
  String? get organizationId => _activeOrganizationId;

  bool get hasActiveOrganization => _activeOrganizationId != null;

  void setActiveOrganization(String organizationId) {
    if (_activeOrganizationId == organizationId) return;

    if (!SessionOrganizationRegistry.isAllowed(organizationId)) {
      MultiTenantIntegrity.assertActiveOrganizationAllowed(
        organizationId: organizationId,
        allowedOrganizationIds: SessionOrganizationRegistry.allowedOrganizationIds,
        operation: 'OrganizationActiveContext.setActiveOrganization',
      );
    }

    final previous = _activeOrganizationId;
    _activeOrganizationId = organizationId;

    HardyOsLogger.info(
      'context.active_organization',
      'Organização ativa alterada',
      {
        'previousOrganizationId': previous,
        'activeOrganizationId': organizationId,
      },
    );

    CoreAuditService.record(
      CoreAuditLogEntry(
        organizationId: organizationId,
        actionType: CoreAuditActionType.activeOrganizationChanged,
        entityType: CoreAuditEntityType.context,
        entityId: organizationId,
        metadata: {
          if (previous != null) 'previousOrganizationId': previous,
        },
      ),
    );

    notifyListeners();
  }

  void clearActiveOrganization() {
    if (_activeOrganizationId == null) return;

    HardyOsLogger.info(
      'context.active_organization',
      'Organização ativa limpa',
      {'previousOrganizationId': _activeOrganizationId},
    );

    _activeOrganizationId = null;
    notifyListeners();
  }
}
