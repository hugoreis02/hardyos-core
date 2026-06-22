import '../domain/entities/analytics_daily_activity.dart';
import '../domain/entities/analytics_event.dart';
import '../domain/entities/analytics_indicator_definition.dart';
import '../domain/entities/analytics_indicator_execution_result.dart';
import '../domain/entities/analytics_indicator_source_type.dart';
import '../domain/entities/analytics_metric_type.dart';
import '../domain/entities/analytics_visualization_type.dart';

/// Motor de execução de indicadores dinâmicos sobre eventos persistidos.
abstract final class AnalyticsIndicatorExecutor {
  static AnalyticsIndicatorExecutionResult execute({
    required AnalyticsIndicatorDefinition definition,
    required List<AnalyticsEvent> events,
  }) {
    if (definition.sourceType != AnalyticsIndicatorSourceType.analyticsEvents) {
      return AnalyticsIndicatorExecutionResult.empty();
    }

    final filtered = _applyFilters(events, definition.filters);
    final grouped = _buildGroupedValues(filtered, definition);
    final value = _computeMetricValue(filtered, definition);
    final series = definition.visualizationType == AnalyticsVisualizationType.line
        ? _buildDailySeries(filtered, definition.filters)
        : const <AnalyticsDailyActivity>[];

    return AnalyticsIndicatorExecutionResult(
      value: value,
      groupedValues: grouped,
      series: series,
    );
  }

  static List<AnalyticsEvent> _applyFilters(
    List<AnalyticsEvent> events,
    Map<String, dynamic> filters,
  ) {
    final eventType = filters['event_type'] as String?;
    final days = filters['days'] as int?;
    final since = days != null
        ? DateTime.now().toUtc().subtract(Duration(days: days))
        : null;

    return events.where((event) {
      if (eventType != null && event.eventType != eventType) return false;
      if (since != null && event.createdAt.toUtc().isBefore(since)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  static double _computeMetricValue(
    List<AnalyticsEvent> events,
    AnalyticsIndicatorDefinition definition,
  ) {
    return switch (definition.metricType) {
      AnalyticsMetricType.count => events.length.toDouble(),
      AnalyticsMetricType.sum => _sumField(events, definition.filters),
      AnalyticsMetricType.avg => _avgField(events, definition.filters),
      AnalyticsMetricType.rate => _rate(events, definition.filters),
    };
  }

  static double _sumField(
    List<AnalyticsEvent> events,
    Map<String, dynamic> filters,
  ) {
    final field = filters['field'] as String? ?? 'value';
    var total = 0.0;
    for (final event in events) {
      total += _readNumericPayload(event.payload, field);
    }
    return total;
  }

  static double _avgField(
    List<AnalyticsEvent> events,
    Map<String, dynamic> filters,
  ) {
    if (events.isEmpty) return 0;
    return _sumField(events, filters) / events.length;
  }

  static double _rate(
    List<AnalyticsEvent> events,
    Map<String, dynamic> filters,
  ) {
    final numeratorType =
        filters['numerator_event_type'] as String? ?? filters['event_type'];
    final denominatorType = filters['denominator_event_type'] as String?;

    if (denominatorType == null || denominatorType.isEmpty) {
      return events.isEmpty ? 0 : 1;
    }

    final numerator = events
        .where((event) =>
            numeratorType == null || event.eventType == numeratorType)
        .length;
    final denominator =
        events.where((event) => event.eventType == denominatorType).length;

    if (denominator == 0) return 0;
    return numerator / denominator;
  }

  static Map<String, double> _buildGroupedValues(
    List<AnalyticsEvent> events,
    AnalyticsIndicatorDefinition definition,
  ) {
    final groupBy = definition.groupBy;
    if (groupBy == null || groupBy.isEmpty) {
      if (definition.metricType == AnalyticsMetricType.count &&
          definition.visualizationType == AnalyticsVisualizationType.pie) {
        final counts = <String, double>{};
        for (final event in events) {
          counts[event.eventType] = (counts[event.eventType] ?? 0) + 1;
        }
        return counts;
      }
      return const {};
    }

    final grouped = <String, double>{};
    for (final event in events) {
      final key = switch (groupBy) {
        'user_id' => event.userId,
        _ => event.eventType,
      };
      grouped[key] = (grouped[key] ?? 0) + 1;
    }
    return grouped;
  }

  static List<AnalyticsDailyActivity> _buildDailySeries(
    List<AnalyticsEvent> events,
    Map<String, dynamic> filters,
  ) {
    final days = (filters['days'] as int?) ?? 7;
    final today = DateTime.utc(
      DateTime.now().toUtc().year,
      DateTime.now().toUtc().month,
      DateTime.now().toUtc().day,
    );
    final startDay = today.subtract(Duration(days: days - 1));
    final counts = <DateTime, int>{};

    for (var offset = 0; offset < days; offset++) {
      counts[startDay.add(Duration(days: offset))] = 0;
    }

    for (final event in events) {
      final created = event.createdAt.toUtc();
      final day = DateTime.utc(created.year, created.month, created.day);
      if (counts.containsKey(day)) {
        counts[day] = (counts[day] ?? 0) + 1;
      }
    }

    return counts.entries
        .map(
          (entry) => AnalyticsDailyActivity(
            date: entry.key,
            count: entry.value,
          ),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  static double _readNumericPayload(Map<String, dynamic> payload, String field) {
    final value = payload[field];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
