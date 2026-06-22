import '../../application/auth/models/auth_session.dart';
import '../../application/organization_active_context.dart';
import '../observability/hardyos_logger.dart';
import '../observability/observability_hooks.dart';
import 'session_organization_registry.dart';

/// Verificações defensivas de sincronização entre contexts (Fase 6.8).
///
/// Registra warnings — nunca lança exceções fatais para inconsistências
/// recuperáveis.
abstract final class ContextSynchronizationGuard {
  static void verifyAfterSessionApply({
    required AuthSession session,
    required OrganizationActiveContext activeContext,
  }) {
    if (!session.isAuthenticated) {
      _verifyLoggedOut(activeContext);
      return;
    }

    final activeId = activeContext.activeOrganizationId;
    final sessionOrgId = session.activeOrganizationId;
    final registry = SessionOrganizationRegistry.allowedOrganizationIds;

    if (session.status == AuthSessionStatus.authenticated &&
        activeId == null) {
      _warn(
        'Sessão autenticada sem organização ativa no contexto.',
        {
          'sessionOrganizationId': sessionOrgId,
          'registrySize': registry.length,
        },
      );
    }

    if (sessionOrgId != null &&
        activeId != null &&
        sessionOrgId != activeId) {
      _warn(
        'Divergência entre AuthSession e OrganizationActiveContext.',
        {
          'sessionOrganizationId': sessionOrgId,
          'activeOrganizationId': activeId,
        },
      );
    }

    if (activeId != null &&
        registry.isNotEmpty &&
        !SessionOrganizationRegistry.isAllowed(activeId)) {
      _warn(
        'Organização ativa fora do SessionOrganizationRegistry.',
        {'activeOrganizationId': activeId},
      );
    }

    if (sessionOrgId != null &&
        registry.isNotEmpty &&
        !SessionOrganizationRegistry.isAllowed(sessionOrgId)) {
      _warn(
        'Organização da sessão fora do SessionOrganizationRegistry.',
        {'sessionOrganizationId': sessionOrgId},
      );
    }
  }

  static void _verifyLoggedOut(OrganizationActiveContext activeContext) {
    if (activeContext.activeOrganizationId != null) {
      _warn(
        'Contexto ativo residual após logout.',
        {'activeOrganizationId': activeContext.activeOrganizationId},
      );
    }

    if (SessionOrganizationRegistry.allowedOrganizationIds.isNotEmpty) {
      _warn(
        'SessionOrganizationRegistry residual após logout.',
        {
          'registrySize':
              SessionOrganizationRegistry.allowedOrganizationIds.length,
        },
      );
    }
  }

  static void _warn(String message, Map<String, dynamic> metadata) {
    HardyOsLogger.warn('context.sync', message, metadata);
    ObservabilityHooks.recordContextInconsistency?.call(
      origin: 'context.sync',
      message: message,
      metadata: metadata,
    );
  }
}
