import '../../domain/entities/business_event_type.dart';
import '../../domain/entities/core_business_event.dart';

class CoreBusinessEventModel {
  const CoreBusinessEventModel({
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

  factory CoreBusinessEventModel.fromJson(Map<String, dynamic> json) {
    return CoreBusinessEventModel(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      userId: json['user_id'] as String,
      moduleSource: BusinessModuleSource.fromValue(
        json['module_source'] as String? ?? 'analytics',
      ),
      eventType: json['event_type'] as String,
      eventCategory: BusinessEventCategory.values.firstWhere(
        (category) => category.value == json['event_category'],
        orElse: () => BusinessEventCategory.custom,
      ),
      title: json['title'] as String?,
      description: json['description'] as String?,
      value: (json['value'] as num?)?.toDouble(),
      currency: json['currency'] as String?,
      relatedEntityType: json['related_entity_type'] as String?,
      relatedEntityId: json['related_entity_id'] as String?,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? const {}),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  factory CoreBusinessEventModel.fromEntity(CoreBusinessEvent entity) {
    return CoreBusinessEventModel(
      id: entity.id,
      organizationId: entity.organizationId,
      userId: entity.userId,
      moduleSource: entity.moduleSource,
      eventType: entity.eventType,
      eventCategory: entity.eventCategory,
      title: entity.title,
      description: entity.description,
      value: entity.value,
      currency: entity.currency,
      relatedEntityType: entity.relatedEntityType,
      relatedEntityId: entity.relatedEntityId,
      metadata: entity.metadata,
      createdAt: entity.createdAt,
    );
  }

  CoreBusinessEvent toEntity() => CoreBusinessEvent(
        id: id,
        organizationId: organizationId,
        userId: userId,
        moduleSource: moduleSource,
        eventType: eventType,
        eventCategory: eventCategory,
        title: title,
        description: description,
        value: value,
        currency: currency,
        relatedEntityType: relatedEntityType,
        relatedEntityId: relatedEntityId,
        metadata: metadata,
        createdAt: createdAt,
      );

  Map<String, dynamic> toInsertJson(String organizationId, String userId) {
    return {
      'organization_id': organizationId,
      'user_id': userId,
      'module_source': moduleSource.value,
      'event_type': eventType,
      'event_category': eventCategory.value,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (value != null) 'value': value,
      if (currency != null) 'currency': currency,
      if (relatedEntityType != null) 'related_entity_type': relatedEntityType,
      if (relatedEntityId != null) 'related_entity_id': relatedEntityId,
      'metadata': metadata,
    };
  }
}
