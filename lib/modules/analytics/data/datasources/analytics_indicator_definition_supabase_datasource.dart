import '../../../../infrastructure/supabase/supabase.dart';
import '../../domain/entities/analytics_indicator_source_type.dart';
import '../../domain/entities/analytics_metric_type.dart';
import '../../domain/entities/analytics_visualization_type.dart';
import '../models/analytics_indicator_definition_model.dart';

/// Datasource Supabase para indicadores dinâmicos configuráveis.
class AnalyticsIndicatorDefinitionSupabaseDatasource {
  AnalyticsIndicatorDefinitionSupabaseDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _table = 'analytics_indicator_definitions';

  Future<AnalyticsIndicatorDefinitionModel> insert({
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
    final model = AnalyticsIndicatorDefinitionModel(
      id: '',
      organizationId: organizationId,
      name: name.trim(),
      description: description.trim(),
      sourceType: sourceType,
      metricType: metricType,
      groupBy: groupBy?.trim().isEmpty ?? true ? null : groupBy?.trim(),
      filters: filters,
      visualizationType: visualizationType,
      createdBy: createdBy,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final response = await _client
        .from(_table)
        .insert(model.toInsertJson(organizationId, createdBy))
        .select()
        .single();

    return AnalyticsIndicatorDefinitionModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<List<AnalyticsIndicatorDefinitionModel>> fetchByOrganization(
    String organizationId,
  ) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('organization_id', organizationId)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows
        .map(AnalyticsIndicatorDefinitionModel.fromJson)
        .toList(growable: false);
  }

  Future<AnalyticsIndicatorDefinitionModel?> update({
    required String organizationId,
    required AnalyticsIndicatorDefinitionModel model,
  }) async {
    final response = await _client
        .from(_table)
        .update(model.toUpdateJson(organizationId))
        .eq('organization_id', organizationId)
        .eq('id', model.id)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return AnalyticsIndicatorDefinitionModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<bool> delete(String organizationId, String id) async {
    await _client
        .from(_table)
        .delete()
        .eq('organization_id', organizationId)
        .eq('id', id);
    return true;
  }
}
