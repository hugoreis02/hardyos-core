import '../entities/analytics_indicator_definition.dart';
import '../entities/analytics_indicator_source_type.dart';
import '../entities/analytics_metric_type.dart';
import '../entities/analytics_visualization_type.dart';

/// Contrato de persistência de indicadores dinâmicos (Fase 7.3).
abstract class AnalyticsIndicatorRepository {
  Future<AnalyticsIndicatorDefinition> createIndicator({
    required String organizationId,
    required String createdBy,
    required String name,
    required String description,
    required AnalyticsIndicatorSourceType sourceType,
    required AnalyticsMetricType metricType,
    String? groupBy,
    Map<String, dynamic> filters = const {},
    required AnalyticsVisualizationType visualizationType,
  });

  Future<List<AnalyticsIndicatorDefinition>> getIndicatorsByOrganization(
    String organizationId,
  );

  Future<AnalyticsIndicatorDefinition?> updateIndicator(
    AnalyticsIndicatorDefinition definition,
  );

  Future<bool> deleteIndicator(String organizationId, String id);
}
