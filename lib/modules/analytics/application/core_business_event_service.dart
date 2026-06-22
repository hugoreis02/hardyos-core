import '../../../core/application/auth/auth_session_context.dart';
import '../../../core/application/organization_active_context.dart';
import '../../../core/infrastructure/tenant/tenant_context_exception.dart';
import '../domain/entities/business_event_type.dart';
import '../domain/entities/core_business_event.dart';
import '../domain/repositories/analytics_repository.dart';
import '../domain/repositories/core_business_event_repository.dart';

/// Camada centralizada de entrada de eventos de negócio (Fase 7.3.1).
///
/// Pipeline: [CoreBusinessEvent] → `core_business_events` → `analytics_events`
/// (compatibilidade 7.1) → Query Layer → Indicator Engine → Dashboards.
class CoreBusinessEventService {
  CoreBusinessEventService({
    required CoreBusinessEventRepository repository,
    required AnalyticsRepository analyticsRepository,
    required OrganizationActiveContext activeContext,
    required AuthSessionContext authSession,
    required bool useSupabase,
  })  : _repository = repository,
        _analyticsRepository = analyticsRepository,
        _activeContext = activeContext,
        _authSession = authSession,
        _useSupabase = useSupabase;

  final CoreBusinessEventRepository _repository;
  final AnalyticsRepository _analyticsRepository;
  final OrganizationActiveContext _activeContext;
  final AuthSessionContext _authSession;
  final bool _useSupabase;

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

  Future<List<CoreBusinessEvent>> getEventsByOrganization() {
    final organizationId = _requireOrganizationId('getEventsByOrganization');
    return _repository.getEventsByOrganization(organizationId);
  }

  Future<List<CoreBusinessEvent>> getEventsByType(BusinessEventType eventType) {
    final organizationId = _requireOrganizationId('getEventsByType');
    return _repository.getEventsByType(organizationId, eventType.eventType);
  }

  Future<List<CoreBusinessEvent>> getEventsByEntity({
    required String relatedEntityType,
    required String relatedEntityId,
  }) {
    final organizationId = _requireOrganizationId('getEventsByEntity');
    return _repository.getEventsByEntity(
      organizationId,
      relatedEntityType: relatedEntityType,
      relatedEntityId: relatedEntityId,
    );
  }

  /// Registra evento de negócio na fonte primária e encaminha para analytics.
  Future<CoreBusinessEvent> createBusinessEvent({
    required BusinessEventType eventType,
    BusinessModuleSource moduleSource = BusinessModuleSource.analytics,
    String? title,
    String? description,
    double? value,
    String? currency,
    String? relatedEntityType,
    String? relatedEntityId,
    Map<String, dynamic> metadata = const {},
  }) async {
    if (!_useSupabase) {
      throw StateError('Supabase não configurado (createBusinessEvent).');
    }

    final organizationId = _requireOrganizationId('createBusinessEvent');
    final userId = _requireUserId('createBusinessEvent');
    final sanitizedMetadata = sanitizeMetadata(metadata);

    final draft = CoreBusinessEvent(
      id: '',
      organizationId: organizationId,
      userId: userId,
      moduleSource: moduleSource,
      eventType: eventType.eventType,
      eventCategory: eventType.category,
      title: _sanitizeText(title),
      description: _sanitizeText(description),
      value: value,
      currency: _sanitizeText(currency),
      relatedEntityType: _sanitizeText(relatedEntityType),
      relatedEntityId: relatedEntityId,
      metadata: sanitizedMetadata,
      createdAt: DateTime.now(),
    );

    final saved = await _repository.createEvent(
      organizationId: organizationId,
      userId: userId,
      event: draft,
    );

    await _forwardToAnalyticsCompat(saved);

    return saved;
  }

  /// Registro fail-safe — não bloqueia mutações da UI.
  Future<void> recordBusinessEventSafely({
    required BusinessEventType eventType,
    BusinessModuleSource moduleSource = BusinessModuleSource.analytics,
    String? title,
    String? description,
    double? value,
    String? currency,
    String? relatedEntityType,
    String? relatedEntityId,
    Map<String, dynamic> metadata = const {},
  }) async {
    try {
      await createBusinessEvent(
        eventType: eventType,
        moduleSource: moduleSource,
        title: title,
        description: description,
        value: value,
        currency: currency,
        relatedEntityType: relatedEntityType,
        relatedEntityId: relatedEntityId,
        metadata: metadata,
      );
    } catch (_) {
      // Logging analítico não deve bloquear operação principal.
    }
  }

  Future<void> _forwardToAnalyticsCompat(CoreBusinessEvent event) async {
    try {
      final analyticsPayload = <String, dynamic>{
        ...event.metadata,
        'eventCategory': event.eventCategory.value,
        'moduleSource': event.moduleSource.value,
        if (event.relatedEntityType != null)
          'relatedEntityType': event.relatedEntityType,
        if (event.relatedEntityId != null)
          'relatedEntityId': event.relatedEntityId,
        if (event.value != null) 'value': event.value,
        if (event.currency != null) 'currency': event.currency,
        'coreBusinessEventId': event.id,
      };

      await _analyticsRepository.createEvent(
        organizationId: event.organizationId,
        userId: event.userId,
        eventType: event.eventType,
        title: event.title,
        description: event.description,
        payload: analyticsPayload,
      );
    } catch (_) {
      // Compatibilidade analytics_events — fail-safe.
    }
  }

  static Map<String, dynamic> sanitizeMetadata(Map<String, dynamic> raw) {
    final sanitized = <String, dynamic>{};

    for (final entry in raw.entries) {
      final key = entry.key.trim();
      if (key.isEmpty || key.startsWith('_')) continue;

      final value = entry.value;
      if (value == null) continue;

      if (value is String) {
        final trimmed = value.trim();
        if (trimmed.isNotEmpty) sanitized[key] = trimmed;
      } else if (value is num || value is bool) {
        sanitized[key] = value;
      } else if (value is Map) {
        sanitized[key] = sanitizeMetadata(Map<String, dynamic>.from(value));
      }
    }

    return sanitized;
  }

  static String? _sanitizeText(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
