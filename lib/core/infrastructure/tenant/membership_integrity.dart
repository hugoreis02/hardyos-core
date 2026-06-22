import '../../domain/entities/organization_membership.dart';
import '../observability/hardyos_logger.dart';
import 'tenant_context_exception.dart';

/// Validações centralizadas de persistência de memberships (Fase 6.8).
abstract final class MembershipIntegrity {
  static void assertPersistableFields({
    required String userId,
    required String organizationId,
    required String corporateSectorId,
    required String operation,
  }) {
    if (userId.trim().isEmpty) {
      _reject('user_id obrigatório', operation, {
        'organizationId': organizationId,
      });
    }

    if (organizationId.trim().isEmpty) {
      _reject('organization_id obrigatório', operation, {'userId': userId});
    }

    if (corporateSectorId.trim().isEmpty) {
      _reject('corporate_sector_id obrigatório', operation, {
        'userId': userId,
        'organizationId': organizationId,
      });
    }
  }

  static void assertPersistableMembership(
    OrganizationMembership membership, {
    required String operation,
  }) {
    assertPersistableFields(
      userId: membership.userId,
      organizationId: membership.organizationId,
      corporateSectorId: membership.corporateSectorId,
      operation: operation,
    );
  }

  static Never _reject(
    String message,
    String operation,
    Map<String, dynamic> metadata,
  ) {
    HardyOsLogger.error(
      'integrity.membership',
      message,
      {'operation': operation, ...metadata},
    );
    throw TenantContextException(
      'Membership inválido: $message ($operation).',
    );
  }
}
