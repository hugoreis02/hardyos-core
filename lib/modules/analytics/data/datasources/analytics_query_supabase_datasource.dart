import '../../../../infrastructure/supabase/supabase.dart';
import '../../domain/entities/analytics_daily_activity.dart';
import '../models/analytics_event_model.dart';

/// Datasource de leitura analítica — somente consultas em `analytics_events`.
class AnalyticsQuerySupabaseDatasource {
  AnalyticsQuerySupabaseDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _eventsTable = 'analytics_events';

  Future<int> countEvents(String organizationId) async {
    return _client.countRows(
      _eventsTable,
      valueEq: organizationId,
    );
  }

  Future<Map<String, int>> countEventsByType(String organizationId) async {
    try {
      final response = await _client.rpc(
        'analytics_events_by_type',
        params: {'p_org_id': organizationId},
      );

      final rows = List<Map<String, dynamic>>.from(response as List);
      return {
        for (final row in rows)
          row['event_type'] as String: (row['event_count'] as num).toInt(),
      };
    } catch (_) {
      return _countEventsByTypeFallback(organizationId);
    }
  }

  Future<List<AnalyticsDailyActivity>> countEventsByDay(
    String organizationId, {
    required int days,
  }) async {
    try {
      final response = await _client.rpc(
        'analytics_events_daily_count',
        params: {
          'p_org_id': organizationId,
          'p_days': days,
        },
      );

      final rows = List<Map<String, dynamic>>.from(response as List);
      return rows
          .map(
            (row) => AnalyticsDailyActivity(
              date: DateTime.parse(row['day'] as String),
              count: (row['event_count'] as num).toInt(),
            ),
          )
          .toList(growable: false);
    } catch (_) {
      return _countEventsByDayFallback(organizationId, days: days);
    }
  }

  Future<List<AnalyticsEventModel>> fetchRecentEvents(
    String organizationId, {
    required int limit,
  }) async {
    final response = await _client
        .from(_eventsTable)
        .select()
        .eq('organization_id', organizationId)
        .order('created_at', ascending: false)
        .limit(limit);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(AnalyticsEventModel.fromJson).toList(growable: false);
  }

  Future<List<AnalyticsEventModel>> fetchEventsSince(
    String organizationId,
    DateTime since,
  ) async {
    final response = await _client
        .from(_eventsTable)
        .select()
        .eq('organization_id', organizationId)
        .gte('created_at', since.toUtc().toIso8601String())
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(AnalyticsEventModel.fromJson).toList(growable: false);
  }

  Future<List<AnalyticsEventModel>> fetchEventsForIndicatorExecution(
    String organizationId, {
    int? days,
  }) async {
    var query = _client
        .from(_eventsTable)
        .select()
        .eq('organization_id', organizationId);

    if (days != null && days > 0) {
      final since = DateTime.now().toUtc().subtract(Duration(days: days));
      query = query.gte('created_at', since.toIso8601String());
    }

    final response = await query.order('created_at', ascending: false);
    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(AnalyticsEventModel.fromJson).toList(growable: false);
  }

  Future<Map<String, int>> _countEventsByTypeFallback(
    String organizationId,
  ) async {
    final response = await _client
        .from(_eventsTable)
        .select('event_type')
        .eq('organization_id', organizationId);

    final rows = List<Map<String, dynamic>>.from(response as List);
    final counts = <String, int>{};
    for (final row in rows) {
      final type = row['event_type'] as String? ?? 'unknown';
      counts[type] = (counts[type] ?? 0) + 1;
    }
    return counts;
  }

  Future<List<AnalyticsDailyActivity>> _countEventsByDayFallback(
    String organizationId, {
    required int days,
  }) async {
    final safeDays = days < 1 ? 1 : days;
    final today = DateTime.utc(
      DateTime.now().toUtc().year,
      DateTime.now().toUtc().month,
      DateTime.now().toUtc().day,
    );
    final startDay = today.subtract(Duration(days: safeDays - 1));

    final response = await _client
        .from(_eventsTable)
        .select('created_at')
        .eq('organization_id', organizationId)
        .gte('created_at', startDay.toIso8601String());

    final rows = List<Map<String, dynamic>>.from(response as List);
    final counts = <DateTime, int>{};

    for (var offset = 0; offset < safeDays; offset++) {
      final day = startDay.add(Duration(days: offset));
      counts[day] = 0;
    }

    for (final row in rows) {
      final createdAt = DateTime.parse(row['created_at'] as String).toUtc();
      final day = DateTime.utc(createdAt.year, createdAt.month, createdAt.day);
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
}
