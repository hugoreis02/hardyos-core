import '../../domain/entities/analytics_indicator_entry.dart';

/// Modelo de dados de [AnalyticsIndicatorEntry] para a camada de dados.
class AnalyticsIndicatorEntryModel {
  const AnalyticsIndicatorEntryModel({
    required this.id,
    required this.indicatorId,
    required this.period,
    required this.actualValue,
    this.targetValue,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String indicatorId;
  final String period;
  final double actualValue;
  final double? targetValue;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  AnalyticsIndicatorEntry toEntity() => AnalyticsIndicatorEntry(
        id: id,
        indicatorId: indicatorId,
        period: period,
        actualValue: actualValue,
        targetValue: targetValue,
        notes: notes,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory AnalyticsIndicatorEntryModel.fromEntity(
    AnalyticsIndicatorEntry entity,
  ) {
    return AnalyticsIndicatorEntryModel(
      id: entity.id,
      indicatorId: entity.indicatorId,
      period: entity.period,
      actualValue: entity.actualValue,
      targetValue: entity.targetValue,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory AnalyticsIndicatorEntryModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsIndicatorEntryModel(
      id: json['id'] as String,
      indicatorId: json['indicator_id'] as String,
      period: json['period'] as String,
      actualValue: (json['actual_value'] as num).toDouble(),
      targetValue: json['target_value'] == null
          ? null
          : (json['target_value'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson(String organizationId) {
    return {
      'organization_id': organizationId,
      'indicator_id': indicatorId,
      'period': period,
      'actual_value': actualValue,
      if (targetValue != null) 'target_value': targetValue,
      if (notes != null) 'notes': notes,
    };
  }

  Map<String, dynamic> toUpdateJson(String organizationId) {
    return {
      'organization_id': organizationId,
      'indicator_id': indicatorId,
      'period': period,
      'actual_value': actualValue,
      'target_value': targetValue,
      'notes': notes,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}
