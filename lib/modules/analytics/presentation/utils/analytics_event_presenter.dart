import 'package:flutter/material.dart';

import '../../domain/entities/analytics_event.dart';
import '../models/analytics_activity_item.dart';

/// Mapeia [AnalyticsEvent] para apresentação na UI.
abstract final class AnalyticsEventPresenter {
  static AnalyticsActivityItem fromEvent(AnalyticsEvent event) {
    return AnalyticsActivityItem(
      title: event.title ?? _labelForType(event.eventType),
      description: event.description ?? _descriptionForType(event.eventType),
      time: _formatRelativeTime(event.createdAt),
      icon: _iconForType(event.eventType),
    );
  }

  static String labelForType(String eventType) => _labelForType(eventType);

  static String _labelForType(String eventType) => switch (eventType) {
        'indicator_created' => 'Indicador criado',
        'entry_created' => 'Lançamento registrado',
        _ => eventType.replaceAll('_', ' '),
      };

  static String _descriptionForType(String eventType) => switch (eventType) {
        'indicator_created' => 'Novo indicador adicionado ao catálogo.',
        'entry_created' => 'Novo lançamento registrado no período.',
        _ => 'Evento registrado no Hardy Analytics.',
      };

  static IconData _iconForType(String eventType) => switch (eventType) {
        'indicator_created' => Icons.query_stats_outlined,
        'entry_created' => Icons.post_add_outlined,
        _ => Icons.event_note_outlined,
      };

  static String _formatRelativeTime(DateTime createdAt) {
    final now = DateTime.now().toUtc();
    final created = createdAt.toUtc();
    final difference = now.difference(created);

    if (difference.inMinutes < 1) return 'agora';
    if (difference.inHours < 1) return '${difference.inMinutes} min';
    if (difference.inHours < 24) return '${difference.inHours} h';
    if (difference.inDays < 7) return '${difference.inDays} d';
    return '${created.day.toString().padLeft(2, '0')}/'
        '${created.month.toString().padLeft(2, '0')}';
  }
}
