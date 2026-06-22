import '../../domain/entities/corporate_sector.dart';
import '../../domain/entities/corporate_sector_status.dart';

class CorporateSectorModel {
  const CorporateSectorModel({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String name;
  final CorporateSectorStatus status;
  final DateTime createdAt;

  factory CorporateSectorModel.fromJson(Map<String, dynamic> json) {
    return CorporateSectorModel(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      name: json['name'] as String,
      status: CorporateSectorStatusCodec.fromValue(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'organization_id': organizationId,
      'name': name,
      'status': status.value,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'status': status.value,
    };
  }

  CorporateSector toEntity() {
    return CorporateSector(
      id: id,
      organizationId: organizationId,
      name: name,
      status: status,
      createdAt: createdAt,
    );
  }

  static CorporateSectorModel fromEntity(CorporateSector entity) {
    return CorporateSectorModel(
      id: entity.id,
      organizationId: entity.organizationId,
      name: entity.name,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }
}
