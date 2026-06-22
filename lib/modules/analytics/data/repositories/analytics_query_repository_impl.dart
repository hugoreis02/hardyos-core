import '../../application/analytics_indicator_executor.dart';
import '../../domain/entities/analytics_daily_activity.dart';
import '../../domain/entities/analytics_event.dart';
import '../../domain/entities/analytics_indicator_definition.dart';
import '../../domain/entities/analytics_indicator_execution_result.dart';
import '../../domain/repositories/analytics_query_repository.dart';
import '../datasources/analytics_query_supabase_datasource.dart';
/// Implementação Supabase do [AnalyticsQueryRepository] — somente leitura.
class AnalyticsQueryRepositoryImpl implements AnalyticsQueryRepository {
  AnalyticsQueryRepositoryImpl({
    required bool useSupabase,
    AnalyticsQuerySupabaseDatasource? supabaseDatasource,
  })  : _useSupabase = useSupabase,
        _supabaseDatasource =
            supabaseDatasource ?? AnalyticsQuerySupabaseDatasource();

  final bool _useSupabase;
  final AnalyticsQuerySupabaseDatasource _supabaseDatasource;

  @override
  Future<int> countEvents(String organizationId) async {
    if (!_useSupabase || organizationId.isEmpty) return 0;
    return _supabaseDatasource.countEvents(organizationId);
  }

  @override
  Future<Map<String, int>> countEventsByType(String organizationId) async {
    if (!_useSupabase || organizationId.isEmpty) return const {};
    return _supabaseDatasource.countEventsByType(organizationId);
  }

  @override
  Future<List<AnalyticsEvent>> fetchRecentEvents(
    String organizationId, {
    required int limit,
  }) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];

    final models = await _supabaseDatasource.fetchRecentEvents(
      organizationId,
      limit: limit,
    );
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<AnalyticsEvent>> fetchEventsSince(
    String organizationId,
    DateTime since,
  ) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];

    final models = await _supabaseDatasource.fetchEventsSince(
      organizationId,
      since,
    );
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<AnalyticsDailyActivity>> countEventsByDay(
    String organizationId, {
    required int days,
  }) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];
    return _supabaseDatasource.countEventsByDay(
      organizationId,
      days: days,
    );
  }

  @override
  Future<AnalyticsIndicatorExecutionResult> executeIndicatorDefinition(
    String organizationId,
    AnalyticsIndicatorDefinition definition,
  ) async {
    if (!_useSupabase || organizationId.isEmpty) {
      return AnalyticsIndicatorExecutionResult.empty();
    }

    if (definition.organizationId != organizationId) {
      return AnalyticsIndicatorExecutionResult.empty();
    }

    final days = definition.filters['days'] as int?;
    final models = await _supabaseDatasource.fetchEventsForIndicatorExecution(
      organizationId,
      days: days,
    );
    final events = models.map((model) => model.toEntity()).toList(growable: false);

    return AnalyticsIndicatorExecutor.execute(
      definition: definition,
      events: events,
    );
  }
}
