import '../../domain/entities/user.dart';
import '../observability/hardyos_logger.dart';
import 'tenant_context_exception.dart';

/// Validações de integridade multi-tenant (infraestrutura).
abstract final class MultiTenantIntegrity {
  static void assertUserAuthLink(User user, {required String operation}) {
    if (user.authUserId == null || user.authUserId!.isEmpty) {
      HardyOsLogger.error(
        'integrity.user',
        'Core User sem auth_user_id',
        {'userId': user.id, 'operation': operation},
      );
      throw TenantContextException(
        'Core User deve estar vinculado a auth_user_id ($operation).',
      );
    }
  }

  static void assertActiveOrganizationAllowed({
    required String organizationId,
    required Iterable<String> allowedOrganizationIds,
    required String operation,
  }) {
    final allowed = allowedOrganizationIds.toSet();
    if (!allowed.contains(organizationId)) {
      HardyOsLogger.error(
        'integrity.organization',
        'Organização ativa sem membership válido',
        {
          'organizationId': organizationId,
          'operation': operation,
        },
      );
      throw TenantContextException(
        'Organização "$organizationId" não permitida para esta sessão.',
      );
    }
  }

  static void assertMembershipOrganization({
    required String organizationId,
    required String membershipOrganizationId,
    required String operation,
  }) {
    if (organizationId != membershipOrganizationId) {
      throw TenantContextException(
        'Membership inconsistente com organization_id ($operation).',
      );
    }
  }
}
