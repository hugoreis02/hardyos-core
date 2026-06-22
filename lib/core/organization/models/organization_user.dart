import 'organization_user_role.dart';
import 'organization_user_status.dart';

/// Usuário vinculado à estrutura organizacional do HardyOS.
class OrganizationUser {
  const OrganizationUser({
    required this.id,
    required this.organizationId,
    required this.corporateSectorId,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String corporateSectorId;
  final String name;
  final String email;
  final OrganizationUserRole role;
  final OrganizationUserStatus status;
  final DateTime createdAt;

  /// Alias de compatibilidade.
  String get companyId => organizationId;

  /// Alias de compatibilidade.
  String get sectorId => corporateSectorId;

  bool get isActive => status == OrganizationUserStatus.active;

  OrganizationUser copyWith({
    String? id,
    String? organizationId,
    String? corporateSectorId,
    String? name,
    String? email,
    OrganizationUserRole? role,
    OrganizationUserStatus? status,
    DateTime? createdAt,
  }) {
    return OrganizationUser(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      corporateSectorId: corporateSectorId ?? this.corporateSectorId,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
