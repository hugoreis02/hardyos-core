import 'user.dart';
import 'user_role.dart';
import 'user_status.dart';

/// Relação User ↔ Organization no Core HardyOS.
class OrganizationMembership {
  const OrganizationMembership({
    required this.id,
    required this.userId,
    required this.organizationId,
    required this.corporateSectorId,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String organizationId;
  final String corporateSectorId;
  final UserRole role;
  final UserStatus status;
  final DateTime createdAt;

  OrganizationMembership copyWith({
    String? id,
    String? userId,
    String? organizationId,
    String? corporateSectorId,
    UserRole? role,
    UserStatus? status,
    DateTime? createdAt,
  }) {
    return OrganizationMembership(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      organizationId: organizationId ?? this.organizationId,
      corporateSectorId: corporateSectorId ?? this.corporateSectorId,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Visão composta de usuário dentro de uma organização.
class OrganizationMember {
  const OrganizationMember({
    required this.user,
    required this.membership,
  });

  final User user;
  final OrganizationMembership membership;

  String get id => user.id;

  String get organizationId => membership.organizationId;

  String get corporateSectorId => membership.corporateSectorId;

  String get name => user.name;

  String get email => user.email;

  UserRole get role => membership.role;

  UserStatus get status => membership.status;

  DateTime get createdAt => membership.createdAt;
}
