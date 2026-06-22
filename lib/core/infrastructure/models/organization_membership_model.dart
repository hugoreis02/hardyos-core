import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/entities/user_status.dart';

class OrganizationMembershipModel {
  const OrganizationMembershipModel({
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

  factory OrganizationMembershipModel.fromJson(Map<String, dynamic> json) {
    return OrganizationMembershipModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      organizationId: json['organization_id'] as String,
      corporateSectorId: json['corporate_sector_id'] as String,
      role: UserRole.fromValue(json['role'] as String),
      status: UserStatusCodec.fromValue(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'organization_id': organizationId,
      'corporate_sector_id': corporateSectorId,
      'role': role.value,
      'status': status.value,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'corporate_sector_id': corporateSectorId,
      'role': role.value,
      'status': status.value,
    };
  }

  OrganizationMembership toEntity() {
    return OrganizationMembership(
      id: id,
      userId: userId,
      organizationId: organizationId,
      corporateSectorId: corporateSectorId,
      role: role,
      status: status,
      createdAt: createdAt,
    );
  }

  static OrganizationMembershipModel fromEntity(OrganizationMembership entity) {
    return OrganizationMembershipModel(
      id: entity.id,
      userId: entity.userId,
      organizationId: entity.organizationId,
      corporateSectorId: entity.corporateSectorId,
      role: entity.role,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }
}
