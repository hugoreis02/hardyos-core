import '../entities/organization_membership.dart';
import '../entities/user_role.dart';
import '../entities/user_status.dart';

/// Contrato de persistência de vínculos User ↔ Organization.
abstract class OrganizationMembershipRepository {
  Future<List<OrganizationMembership>> listByUserId(String userId);

  Future<OrganizationMembership> linkToOrganization({
    required String userId,
    required String organizationId,
    required String corporateSectorId,
    UserRole role,
    UserStatus status,
  });

  Future<OrganizationMembership?> updateMembership({
    required String organizationId,
    required OrganizationMembership membership,
  });
}
