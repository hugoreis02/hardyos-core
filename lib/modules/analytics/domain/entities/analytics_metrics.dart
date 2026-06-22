import 'analytics_daily_activity.dart';
import 'analytics_event.dart';

/// Agregado de métricas de leitura do Hardy Analytics (Fase 7.2).
class AnalyticsMetrics {
  const AnalyticsMetrics({
    required this.totalEvents,
    required this.eventsByType,
    required this.recentActivity,
    required this.dailyActivityTrend,
    required this.generatedAt,
  });

  final int totalEvents;
  final Map<String, int> eventsByType;
  final List<AnalyticsEvent> recentActivity;
  final List<AnalyticsDailyActivity> dailyActivityTrend;
  final DateTime generatedAt;

  factory AnalyticsMetrics.empty({DateTime? generatedAt}) {
    return AnalyticsMetrics(
      totalEvents: 0,
      eventsByType: const {},
      recentActivity: const [],
      dailyActivityTrend: const [],
      generatedAt: generatedAt ?? DateTime.now().toUtc(),
    );
  }
}
