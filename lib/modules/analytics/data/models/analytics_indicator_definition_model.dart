import '../../domain/entities/analytics_indicator_definition.dart';
import '../../domain/entities/analytics_indicator_source_type.dart';
import '../../domain/entities/analytics_metric_type.dart';
import '../../domain/entities/analytics_visualization_type.dart';

class AnalyticsIndicatorDefinitionModel {
  const AnalyticsIndicatorDefinitionModel({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.description,
    required this.sourceType,
    required this.metricType,
    this.groupBy,
    this.filters = const {},
    required this.visualizationType,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String organizationId;
  final String name;
  final String description;
  final AnalyticsIndicatorSourceType sourceType;
  final AnalyticsMetricType metricType;
  final String? groupBy;
  final Map<String, dynamic> filters;
  final AnalyticsVisualizationType visualizationType;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AnalyticsIndicatorDefinitionModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsIndicatorDefinitionModel(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      sourceType: AnalyticsIndicatorSourceType.fromValue(
        json['source_type'] as String? ?? 'analytics_events',
      ),
      metricType: AnalyticsMetricType.fromValue(
        json['metric_type'] as String? ?? 'count',
      ),
      groupBy: json['group_by'] as String?,
      filters: Map<String, dynamic>.from(json['filters'] as Map? ?? const {}),
      visualizationType: AnalyticsVisualizationType.fromValue(
        json['visualization_type'] as String? ?? 'number',
      ),
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  factory AnalyticsIndicatorDefinitionModel.fromEntity(
    AnalyticsIndicatorDefinition entity,
  ) {
    return AnalyticsIndicatorDefinitionModel(
      id: entity.id,
      organizationId: entity.organizationId,
      name: entity.name,
      description: entity.description,
      sourceType: entity.sourceType,
      metricType: entity.metricType,
      groupBy: entity.groupBy,
      filters: entity.filters,
      visualizationType: entity.visualizationType,
      createdBy: entity.createdBy,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  AnalyticsIndicatorDefinition toEntity() => AnalyticsIndicatorDefinition(
        id: id,
        organizationId: organizationId,
        name: name,
        description: description,
        sourceType: sourceType,
        metricType: metricType,
        groupBy: groupBy,
        filters: filters,
        visualizationType: visualizationType,
        createdBy: createdBy,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  Map<String, dynamic> toInsertJson(String organizationId, String createdBy) {
    return {
      'organization_id': organizationId,
      'name': name,
      'description': description,
      'source_type': sourceType.value,
      'metric_type': metricType.value,
      if (groupBy != null && groupBy!.isNotEmpty) 'group_by': groupBy,
      'filters': filters,
      'visualization_type': visualizationType.value,
      'created_by': createdBy,
    };
  }

  Map<String, dynamic> toUpdateJson(String organizationId) {
    return {
      'organization_id': organizationId,
      'name': name,
      'description': description,
      'source_type': sourceType.value,
      'metric_type': metricType.value,
      'group_by': groupBy,
      'filters': filters,
      'visualization_type': visualizationType.value,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}
