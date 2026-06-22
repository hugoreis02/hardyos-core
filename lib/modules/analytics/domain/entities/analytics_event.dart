/// Evento persistido do Hardy Analytics (Fase 7.1).
class AnalyticsEvent {
  const AnalyticsEvent({
    required this.id,
    required this.organizationId,
    required this.userId,
    required this.eventType,
    this.title,
    this.description,
    this.payload = const {},
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String userId;
  final String eventType;
  final String? title;
  final String? description;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
}
