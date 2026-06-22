import '../../domain/entities/company_unit.dart';
import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_status.dart';
import '../../domain/entities/organization_type.dart';

class OrganizationModel {
  const OrganizationModel({
    required this.id,
    required this.type,
    required this.document,
    required this.name,
    this.tradeName,
    required this.status,
    required this.units,
  });

  final String id;
  final OrganizationType type;
  final String document;
  final String name;
  final String? tradeName;
  final OrganizationStatus status;
  final List<CompanyUnitModel> units;

  factory OrganizationModel.fromJson(
    Map<String, dynamic> json, {
    List<CompanyUnitModel> units = const [],
  }) {
    return OrganizationModel(
      id: json['id'] as String,
      type: OrganizationTypeCodec.fromValue(json['type'] as String),
      document: json['document'] as String,
      name: json['name'] as String,
      tradeName: json['trade_name'] as String?,
      status: OrganizationStatusCodec.fromValue(json['status'] as String),
      units: units,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'type': type.value,
      'document': document,
      'name': name,
      'trade_name': tradeName,
      'status': status.value,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'type': type.value,
      'document': document,
      'name': name,
      'trade_name': tradeName,
      'status': status.value,
    };
  }

  Organization toEntity() {
    return Organization(
      id: id,
      type: type,
      document: document,
      name: name,
      tradeName: tradeName,
      status: status,
      units: units.map((unit) => unit.toEntity()).toList(),
    );
  }

  static OrganizationModel fromEntity(Organization entity) {
    return OrganizationModel(
      id: entity.id,
      type: entity.type,
      document: entity.document,
      name: entity.name,
      tradeName: entity.tradeName,
      status: entity.status,
      units: entity.units
          .map((unit) => CompanyUnitModel.fromEntity(unit, entity.id))
          .toList(growable: false),
    );
  }
}

class CompanyUnitModel {
  const CompanyUnitModel({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.type,
  });

  final String id;
  final String organizationId;
  final String name;
  final String type;

  factory CompanyUnitModel.fromJson(Map<String, dynamic> json) {
    return CompanyUnitModel(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'organization_id': organizationId,
      'name': name,
      'type': type,
    };
  }

  CompanyUnit toEntity() {
    return CompanyUnit(id: id, name: name, type: type);
  }

  static CompanyUnitModel fromEntity(CompanyUnit entity, String organizationId) {
    return CompanyUnitModel(
      id: entity.id,
      organizationId: organizationId,
      name: entity.name,
      type: entity.type,
    );
  }
}
