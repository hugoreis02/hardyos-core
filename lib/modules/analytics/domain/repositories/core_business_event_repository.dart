import '../entities/core_business_event.dart';

/// Contrato de persistência de eventos de negócio (Fase 7.3.1).
abstract class CoreBusinessEventRepository {
  Future<CoreBusinessEvent> createEvent({
    required String organizationId,
    required String userId,
    required CoreBusinessEvent event,
  });

  Future<List<CoreBusinessEvent>> getEventsByOrganization(String organizationId);

  Future<List<CoreBusinessEvent>> getEventsByType(
    String organizationId,
    String eventType,
  );

  Future<List<CoreBusinessEvent>> getEventsByEntity(
    String organizationId, {
    required String relatedEntityType,
    required String relatedEntityId,
  });
}
