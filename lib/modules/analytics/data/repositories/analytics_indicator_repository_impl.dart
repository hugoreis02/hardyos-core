import '../../domain/entities/analytics_indicator_definition.dart';
import '../../domain/entities/analytics_indicator_source_type.dart';
import '../../domain/entities/analytics_metric_type.dart';
import '../../domain/entities/analytics_visualization_type.dart';
import '../../domain/repositories/analytics_indicator_repository.dart';
import '../datasources/analytics_indicator_definition_supabase_datasource.dart';
import '../models/analytics_indicator_definition_model.dart';

class AnalyticsIndicatorRepositoryImpl implements AnalyticsIndicatorRepository {
  AnalyticsIndicatorRepositoryImpl({
    required bool useSupabase,
    AnalyticsIndicatorDefinitionSupabaseDatasource? supabaseDatasource,
  })  : _useSupabase = useSupabase,
        _supabaseDatasource =
            supabaseDatasource ?? AnalyticsIndicatorDefinitionSupabaseDatasource();

  final bool _useSupabase;
  final AnalyticsIndicatorDefinitionSupabaseDatasource _supabaseDatasource;

  @override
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
  }) async {
    _requireSupabase('createIndicator');
    final saved = await _supabaseDatasource.insert(
      organizationId: organizationId,
      createdBy: createdBy,
      name: name,
      description: description,
      sourceType: sourceType,
      metricType: metricType,
      groupBy: groupBy,
      filters: filters,
      visualizationType: visualizationType,
    );
    return saved.toEntity();
  }

  @override
  Future<List<AnalyticsIndicatorDefinition>> getIndicatorsByOrganization(
    String organizationId,
  ) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];

    final models =
        await _supabaseDatasource.fetchByOrganization(organizationId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<AnalyticsIndicatorDefinition?> updateIndicator(
    AnalyticsIndicatorDefinition definition,
  ) async {
    _requireSupabase('updateIndicator');
    final updated = await _supabaseDatasource.update(
      organizationId: definition.organizationId,
      model: AnalyticsIndicatorDefinitionModel.fromEntity(
        definition.copyWith(updatedAt: DateTime.now()),
      ),
    );
    return updated?.toEntity();
  }

  @override
  Future<bool> deleteIndicator(String organizationId, String id) async {
    if (!_useSupabase || organizationId.isEmpty) return false;
    return _supabaseDatasource.delete(organizationId, id);
  }

  void _requireSupabase(String operation) {
    if (!_useSupabase) {
      throw StateError('Supabase não configurado ($operation).');
    }
  }
}
