import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/entities/user_status.dart';
import '../../organization/models/organization_user.dart';
import '../../organization/models/organization_user_role.dart';
import '../../organization/models/organization_user_status.dart';

/// Converte entidades de domínio para modelos de apresentação legados.
abstract final class OrganizationUserMapper {
  static OrganizationUser fromMember(OrganizationMember member) {
    return OrganizationUser(
      id: member.id,
      organizationId: member.organizationId,
      corporateSectorId: member.corporateSectorId,
      name: member.name,
      email: member.email,
      role: _mapRole(member.role),
      status: _mapStatus(member.status),
      createdAt: member.createdAt,
    );
  }

  static List<OrganizationUser> fromMembers(List<OrganizationMember> members) {
    return members.map(fromMember).toList(growable: false);
  }

  static OrganizationUserRole _mapRole(UserRole role) {
    return OrganizationUserRole.fromValue(role.value);
  }

  static OrganizationUserStatus _mapStatus(UserStatus status) {
    return switch (status) {
      UserStatus.active => OrganizationUserStatus.active,
      UserStatus.inactive => OrganizationUserStatus.inactive,
    };
  }

  static UserRole toDomainRole(OrganizationUserRole role) {
    return UserRole.fromValue(role.value);
  }

  static UserStatus toDomainStatus(OrganizationUserStatus status) {
    return switch (status) {
      OrganizationUserStatus.active => UserStatus.active,
      OrganizationUserStatus.inactive => UserStatus.inactive,
    };
  }
}
