import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/indicator_unit.dart';

/// Modelo de dados de [AnalyticsIndicator] para a camada de dados.
class AnalyticsIndicatorModel {
  const AnalyticsIndicatorModel({
    required this.id,
    required this.name,
    required this.description,
    required this.sectorId,
    required this.unit,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String sectorId;
  final IndicatorUnit unit;
  final DateTime createdAt;
  final DateTime updatedAt;

  AnalyticsIndicator toEntity() => AnalyticsIndicator(
        id: id,
        name: name,
        description: description,
        sectorId: sectorId,
        unit: unit,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory AnalyticsIndicatorModel.fromEntity(AnalyticsIndicator entity) {
    return AnalyticsIndicatorModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      sectorId: entity.sectorId,
      unit: entity.unit,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory AnalyticsIndicatorModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsIndicatorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      sectorId: json['sector_id'] as String,
      unit: IndicatorUnit.fromValue(json['unit'] as String? ?? 'number'),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson(String organizationId) {
    return {
      'organization_id': organizationId,
      'sector_id': sectorId,
      'name': name,
      'description': description,
      'unit': unit.value,
    };
  }

  Map<String, dynamic> toUpdateJson(String organizationId) {
    return {
      'organization_id': organizationId,
      'sector_id': sectorId,
      'name': name,
      'description': description,
      'unit': unit.value,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  AnalyticsIndicatorModel copyWith({
    String? id,
    String? name,
    String? description,
    String? sectorId,
    IndicatorUnit? unit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnalyticsIndicatorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sectorId: sectorId ?? this.sectorId,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
