import '../../../core/application/auth/auth_session_context.dart';
import '../../../core/application/organization_active_context.dart';
import '../../../core/infrastructure/tenant/tenant_context_exception.dart';
import '../domain/entities/analytics_indicator_definition.dart';
import '../domain/entities/analytics_indicator_source_type.dart';
import '../domain/entities/analytics_metric_type.dart';
import '../domain/entities/analytics_visualization_type.dart';
import '../domain/repositories/analytics_indicator_repository.dart';

/// Service layer para indicadores dinâmicos configuráveis (Fase 7.3).
class AnalyticsIndicatorService {
  AnalyticsIndicatorService({
    required AnalyticsIndicatorRepository repository,
    required OrganizationActiveContext activeContext,
    required AuthSessionContext authSession,
  })  : _repository = repository,
        _activeContext = activeContext,
        _authSession = authSession;

  final AnalyticsIndicatorRepository _repository;
  final OrganizationActiveContext _activeContext;
  final AuthSessionContext _authSession;

  String _requireOrganizationId(String operation) {
    final organizationId = _activeContext.organizationId;
    if (organizationId == null || organizationId.isEmpty) {
      throw TenantContextException(
        'Organização ativa indisponível ($operation).',
      );
    }
    return organizationId;
  }

  String _requireUserId(String operation) {
    final userId = _authSession.coreUser?.id;
    if (userId == null || userId.isEmpty) {
      throw TenantContextException(
        'Usuário autenticado indisponível ($operation).',
      );
    }
    return userId;
  }

  Future<List<AnalyticsIndicatorDefinition>> getIndicatorsByOrganization() {
    final organizationId = _requireOrganizationId('getIndicatorsByOrganization');
    return _repository.getIndicatorsByOrganization(organizationId);
  }

  Future<AnalyticsIndicatorDefinition> createIndicator({
    required String name,
    required String description,
    required AnalyticsIndicatorSourceType sourceType,
    required AnalyticsMetricType metricType,
    String? groupBy,
    Map<String, dynamic> filters = const {},
    required AnalyticsVisualizationType visualizationType,
  }) {
    final organizationId = _requireOrganizationId('createIndicator');
    final createdBy = _requireUserId('createIndicator');

    return _repository.createIndicator(
      organizationId: organizationId,
      createdBy: createdBy,
      name: name,
      description: description,
      sourceType: sourceType,
      metricType: metricType,
      groupBy: _sanitizeGroupBy(groupBy),
      filters: sanitizeFilters(filters),
      visualizationType: visualizationType,
    );
  }

  Future<AnalyticsIndicatorDefinition?> updateIndicator(
    AnalyticsIndicatorDefinition definition,
  ) {
    final organizationId = _requireOrganizationId('updateIndicator');
    if (definition.organizationId != organizationId) {
      throw TenantContextException(
        'Indicador não pertence à organização ativa.',
      );
    }

    return _repository.updateIndicator(
      definition.copyWith(
        groupBy: _sanitizeGroupBy(definition.groupBy),
        filters: sanitizeFilters(definition.filters),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<bool> deleteIndicator(String id) {
    final organizationId = _requireOrganizationId('deleteIndicator');
    return _repository.deleteIndicator(organizationId, id);
  }

  /// Valida e sanitiza filtros recebidos da UI antes de persistir ou executar.
  static Map<String, dynamic> sanitizeFilters(Map<String, dynamic> raw) {
    final sanitized = <String, dynamic>{};

    final eventType = raw['event_type'];
    if (eventType is String && eventType.trim().isNotEmpty) {
      sanitized['event_type'] = eventType.trim();
    }

    final field = raw['field'];
    if (field is String && field.trim().isNotEmpty) {
      sanitized['field'] = field.trim();
    }

    final numerator = raw['numerator_event_type'];
    if (numerator is String && numerator.trim().isNotEmpty) {
      sanitized['numerator_event_type'] = numerator.trim();
    }

    final denominator = raw['denominator_event_type'];
    if (denominator is String && denominator.trim().isNotEmpty) {
      sanitized['denominator_event_type'] = denominator.trim();
    }

    final days = raw['days'];
    if (days is int && days > 0 && days <= 365) {
      sanitized['days'] = days;
    } else if (days is String) {
      final parsed = int.tryParse(days);
      if (parsed != null && parsed > 0 && parsed <= 365) {
        sanitized['days'] = parsed;
      }
    }

    return sanitized;
  }

  static String? _sanitizeGroupBy(String? groupBy) {
    if (groupBy == null) return null;
    final trimmed = groupBy.trim();
    if (trimmed.isEmpty) return null;
    const allowed = {'event_type', 'user_id'};
    return allowed.contains(trimmed) ? trimmed : null;
  }
}
