import '../entities/organization_membership.dart';
import '../entities/user.dart';
import '../entities/user_role.dart';
import '../entities/user_status.dart';

/// Contrato de persistência de usuários e vínculos organizacionais do Core.
abstract class UserRepository {
  Future<User> create({
    required String name,
    required String email,
    String? authUserId,
  });

  Future<User?> getByEmail(String email);

  Future<User?> getByAuthUserId(String authUserId);

  Future<User?> linkAuthUserId({
    required String userId,
    required String authUserId,
  });

  Future<User?> getById({
    required String organizationId,
    required String id,
  });

  Future<List<OrganizationMember>> listByOrganization(String organizationId);

  Future<User?> update({
    required String organizationId,
    required User user,
  });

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
