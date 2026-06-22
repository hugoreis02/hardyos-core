import '../../../core/application/organization_active_context.dart';
import '../../../core/infrastructure/tenant/tenant_context_exception.dart';
import '../domain/entities/analytics_daily_activity.dart';
import '../domain/entities/analytics_event.dart';
import '../domain/entities/analytics_indicator_definition.dart';
import '../domain/entities/analytics_indicator_execution_result.dart';
import '../domain/entities/analytics_metrics.dart';
import '../domain/repositories/analytics_query_repository.dart';
import 'analytics_indicator_service.dart';
/// Camada de leitura inteligente do Hardy Analytics (Fase 7.2).
///
/// Responsabilidade exclusiva: consultas e agregações em `analytics_events`.
/// Nunca escreve dados e nunca aceita `organization_id` da UI.
class AnalyticsQueryService {
  AnalyticsQueryService({
    required AnalyticsQueryRepository repository,
    required OrganizationActiveContext activeContext,
  })  : _repository = repository,
        _activeContext = activeContext;

  final AnalyticsQueryRepository _repository;
  final OrganizationActiveContext _activeContext;

  String _requireOrganizationId(String operation) {
    final organizationId = _activeContext.organizationId;
    if (organizationId == null || organizationId.isEmpty) {
      throw TenantContextException(
        'Organização ativa indisponível ($operation).',
      );
    }
    return organizationId;
  }

  Future<int> getTotalEvents() async {
    final organizationId = _requireOrganizationId('getTotalEvents');
    return _repository.countEvents(organizationId);
  }

  Future<Map<String, int>> getEventsByType() async {
    final organizationId = _requireOrganizationId('getEventsByType');
    return _repository.countEventsByType(organizationId);
  }

  Future<List<AnalyticsEvent>> getRecentEvents({int limit = 10}) async {
    final organizationId = _requireOrganizationId('getRecentEvents');
    return _repository.fetchRecentEvents(
      organizationId,
      limit: limit,
    );
  }

  Future<List<AnalyticsEvent>> getActivityTimeline({int lastDays = 30}) async {
    final organizationId = _requireOrganizationId('getActivityTimeline');
    final since = DateTime.now().toUtc().subtract(Duration(days: lastDays));
    return _repository.fetchEventsSince(organizationId, since);
  }

  Future<List<AnalyticsDailyActivity>> getEventsCountByDay({int days = 7}) async {
    final organizationId = _requireOrganizationId('getEventsCountByDay');
    return _repository.countEventsByDay(
      organizationId,
      days: days,
    );
  }

  /// Consolida métricas para o dashboard overview.
  Future<AnalyticsMetrics> getMetrics({
    int recentLimit = 10,
    int trendDays = 7,
  }) async {
    try {
      final organizationId = _requireOrganizationId('getMetrics');

      final results = await Future.wait([
        _repository.countEvents(organizationId),
        _repository.countEventsByType(organizationId),
        _repository.fetchRecentEvents(organizationId, limit: recentLimit),
        _repository.countEventsByDay(organizationId, days: trendDays),
      ]);

      return AnalyticsMetrics(
        totalEvents: results[0] as int,
        eventsByType: results[1] as Map<String, int>,
        recentActivity: results[2] as List<AnalyticsEvent>,
        dailyActivityTrend: results[3] as List<AnalyticsDailyActivity>,
        generatedAt: DateTime.now().toUtc(),
      );
    } on TenantContextException {
      return AnalyticsMetrics.empty();
    }
  }

  /// Executa um indicador dinâmico configurado pela organização.
  Future<AnalyticsIndicatorExecutionResult> executeIndicator(
    AnalyticsIndicatorDefinition definition,
  ) async {
    final organizationId = _requireOrganizationId('executeIndicator');

    if (definition.organizationId != organizationId) {
      throw TenantContextException(
        'Indicador não pertence à organização ativa.',
      );
    }

    final sanitized = definition.copyWith(
      filters: AnalyticsIndicatorService.sanitizeFilters(definition.filters),
    );

    return _repository.executeIndicatorDefinition(organizationId, sanitized);
  }
}
