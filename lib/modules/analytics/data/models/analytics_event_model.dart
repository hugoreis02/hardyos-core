import '../../domain/entities/analytics_event.dart';

class AnalyticsEventModel {
  const AnalyticsEventModel({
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

  factory AnalyticsEventModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsEventModel(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      userId: json['user_id'] as String,
      eventType: json['event_type'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      payload: Map<String, dynamic>.from(
        json['payload'] as Map? ?? const {},
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'organization_id': organizationId,
      'user_id': userId,
      'event_type': eventType,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      'payload': payload,
    };
  }

  AnalyticsEvent toEntity() => AnalyticsEvent(
        id: id,
        organizationId: organizationId,
        userId: userId,
        eventType: eventType,
        title: title,
        description: description,
        payload: payload,
        createdAt: createdAt,
      );
}
