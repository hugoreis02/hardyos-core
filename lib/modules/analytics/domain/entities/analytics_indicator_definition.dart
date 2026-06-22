import 'analytics_indicator_source_type.dart';
import 'analytics_metric_type.dart';
import 'analytics_visualization_type.dart';

/// Definição configurável de indicador dinâmico por organização (Fase 7.3).
class AnalyticsIndicatorDefinition {
  const AnalyticsIndicatorDefinition({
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

  AnalyticsIndicatorDefinition copyWith({
    String? id,
    String? organizationId,
    String? name,
    String? description,
    AnalyticsIndicatorSourceType? sourceType,
    AnalyticsMetricType? metricType,
    String? groupBy,
    Map<String, dynamic>? filters,
    AnalyticsVisualizationType? visualizationType,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnalyticsIndicatorDefinition(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      name: name ?? this.name,
      description: description ?? this.description,
      sourceType: sourceType ?? this.sourceType,
      metricType: metricType ?? this.metricType,
      groupBy: groupBy ?? this.groupBy,
      filters: filters ?? this.filters,
      visualizationType: visualizationType ?? this.visualizationType,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
