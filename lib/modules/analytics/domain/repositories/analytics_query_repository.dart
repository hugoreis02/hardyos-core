import '../entities/analytics_daily_activity.dart';
import '../entities/analytics_event.dart';
import '../entities/analytics_indicator_definition.dart';
import '../entities/analytics_indicator_execution_result.dart';

/// Contrato de leitura analítica do Hardy Analytics (Fase 7.2).
///
/// Somente consultas — sem mutações.
abstract class AnalyticsQueryRepository {
  Future<int> countEvents(String organizationId);

  Future<Map<String, int>> countEventsByType(String organizationId);

  Future<List<AnalyticsEvent>> fetchRecentEvents(
    String organizationId, {
    required int limit,
  });

  Future<List<AnalyticsEvent>> fetchEventsSince(
    String organizationId,
    DateTime since,
  );

  Future<List<AnalyticsDailyActivity>> countEventsByDay(
    String organizationId, {
    required int days,
  });

  /// Executa um indicador dinâmico sobre eventos da organização.
  Future<AnalyticsIndicatorExecutionResult> executeIndicatorDefinition(
    String organizationId,
    AnalyticsIndicatorDefinition definition,
  );
}