import 'business_event_type.dart';

/// Evento de negócio centralizado do HardyOS (Fase 7.3.1).
///
/// Fonte primária de fatos de negócio; [analytics_events] é camada compatível.
class CoreBusinessEvent {
  const CoreBusinessEvent({
    required this.id,
    required this.organizationId,
    required this.userId,
    required this.moduleSource,
    required this.eventType,
    required this.eventCategory,
    this.title,
    this.description,
    this.value,
    this.currency,
    this.relatedEntityType,
    this.relatedEntityId,
    this.metadata = const {},
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String userId;
  final BusinessModuleSource moduleSource;
  final String eventType;
  final BusinessEventCategory eventCategory;
  final String? title;
  final String? description;
  final double? value;
  final String? currency;
  final String? relatedEntityType;
  final String? relatedEntityId;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
}
