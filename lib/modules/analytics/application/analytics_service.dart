import '../../../core/application/auth/auth_session_context.dart';

import '../../../core/application/organization_active_context.dart';

import '../../../core/infrastructure/tenant/tenant_context_exception.dart';

import '../domain/entities/analytics_indicator.dart';

import '../domain/entities/analytics_indicator_entry.dart';

import '../domain/entities/business_event_type.dart';

import '../domain/entities/core_business_event.dart';

import '../domain/entities/indicator_unit.dart';

import '../domain/entities/metric.dart';

import '../domain/entities/report.dart';

import '../domain/repositories/analytics_repository.dart';

import '../domain/results/analytics_delete_result.dart';

import 'core_business_event_service.dart';



/// Camada de aplicação do Hardy Analytics — injeta contexto multi-tenant e auth.

class AnalyticsService {

  AnalyticsService({

    required AnalyticsRepository repository,

    required CoreBusinessEventService businessEventService,

    required OrganizationActiveContext activeContext,

    required AuthSessionContext authSession,

  })  : _repository = repository,

        _businessEventService = businessEventService,

        _activeContext = activeContext,

        _authSession = authSession;



  final AnalyticsRepository _repository;

  final CoreBusinessEventService _businessEventService;

  final OrganizationActiveContext _activeContext;

  final AuthSessionContext _authSession;



  AnalyticsRepository get repository => _repository;



  CoreBusinessEventService get businessEventService => _businessEventService;



  String? _requireOrganizationId(String operation) {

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



  Future<List<AnalyticsIndicator>> getIndicators() =>

      _repository.getIndicators();



  Future<AnalyticsIndicator> createIndicator({

    required String name,

    required String description,

    required String sectorId,

    required IndicatorUnit unit,

  }) async {

    _requireOrganizationId('createIndicator');

    final created = await _repository.createIndicator(

      name: name,

      description: description,

      sectorId: sectorId,

      unit: unit,

    );



    await _businessEventService.recordBusinessEventSafely(

      eventType: BusinessEventType.indicatorCreated,

      moduleSource: BusinessModuleSource.analytics,

      title: created.name,

      description: created.description,

      relatedEntityType: 'analytics_indicator',

      relatedEntityId: created.id,

      metadata: {

        'indicatorId': created.id,

        'sectorId': created.sectorId,

        'unit': created.unit.value,

      },

    );



    return created;

  }



  Future<AnalyticsIndicator?> updateIndicator(AnalyticsIndicator indicator) {

    _requireOrganizationId('updateIndicator');

    return _repository.updateIndicator(indicator);

  }



  Future<AnalyticsDeleteResult> deleteIndicator(String id) {

    _requireOrganizationId('deleteIndicator');

    return _repository.deleteIndicator(id);

  }



  Future<List<AnalyticsIndicatorEntry>> getEntries() => _repository.getEntries();



  Future<AnalyticsIndicatorEntry> createEntry({

    required String indicatorId,

    required String period,

    required double actualValue,

    double? targetValue,

    String? notes,

  }) async {

    _requireOrganizationId('createEntry');

    final created = await _repository.createEntry(

      indicatorId: indicatorId,

      period: period,

      actualValue: actualValue,

      targetValue: targetValue,

      notes: notes,

    );



    await _businessEventService.recordBusinessEventSafely(

      eventType: BusinessEventType.entryCreated,

      moduleSource: BusinessModuleSource.analytics,

      title: created.period,

      description: notes,

      value: created.actualValue,

      relatedEntityType: 'analytics_indicator_entry',

      relatedEntityId: created.id,

      metadata: {

        'entryId': created.id,

        'indicatorId': created.indicatorId,

        if (created.targetValue != null) 'targetValue': created.targetValue,

        'period': created.period,

      },

    );



    return created;

  }



  Future<AnalyticsIndicatorEntry?> updateEntry(

    AnalyticsIndicatorEntry entry,

  ) {

    _requireOrganizationId('updateEntry');

    return _repository.updateEntry(entry);

  }



  Future<bool> deleteEntry(String id) {

    _requireOrganizationId('deleteEntry');

    return _repository.deleteEntry(id);

  }



  /// Compatibilidade 7.1 — delega ao [CoreBusinessEventService].

  Future<CoreBusinessEvent> createEvent({

    required String eventType,

    String? title,

    String? description,

    Map<String, dynamic> payload = const {},

    double? value,

    String? currency,

    String? relatedEntityType,

    String? relatedEntityId,

  }) {

    _requireOrganizationId('createEvent');

    _requireUserId('createEvent');



    return _businessEventService.createBusinessEvent(

      eventType: BusinessEventType.fromEventType(eventType),

      moduleSource: BusinessModuleSource.analytics,

      title: title,

      description: description,

      value: value,

      currency: currency,

      relatedEntityType: relatedEntityType,

      relatedEntityId: relatedEntityId,

      metadata: payload,

    );

  }



  Future<List<Metric>> getMetrics() => _repository.getMetrics();



  Future<List<Report>> getReports() => _repository.getReports();

}


