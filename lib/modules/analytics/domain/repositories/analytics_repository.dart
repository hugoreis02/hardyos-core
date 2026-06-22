import '../entities/analytics_event.dart';
import '../entities/analytics_indicator.dart';
import '../entities/analytics_indicator_entry.dart';
import '../entities/indicator_unit.dart';
import '../entities/metric.dart';
import '../entities/report.dart';
import '../results/analytics_delete_result.dart';

/// Contrato de acesso aos dados do Hardy Analytics.
///
/// Implementações futuras podem conectar API, Supabase ou Firebase.
/// Setores corporativos são fornecidos pelo Core via [OrganizationContext].
abstract class AnalyticsRepository {
  Future<List<AnalyticsIndicator>> getIndicators();

  Future<AnalyticsIndicator> createIndicator({
    required String name,
    required String description,
    required String sectorId,
    required IndicatorUnit unit,
  });

  Future<AnalyticsIndicator?> updateIndicator(AnalyticsIndicator indicator);

  Future<AnalyticsDeleteResult> deleteIndicator(String id);

  Future<List<AnalyticsIndicatorEntry>> getEntries();

  Future<AnalyticsIndicatorEntry> createEntry({
    required String indicatorId,
    required String period,
    required double actualValue,
    double? targetValue,
    String? notes,
  });

  Future<AnalyticsIndicatorEntry?> updateEntry(
    AnalyticsIndicatorEntry entry,
  );

  Future<bool> deleteEntry(String id);

  Future<AnalyticsEvent> createEvent({
    required String organizationId,
    required String userId,
    required String eventType,
    String? title,
    String? description,
    Map<String, dynamic> payload = const {},
  });

  Future<List<AnalyticsEvent>> getEventsByOrganization(String organizationId);

  Future<List<Metric>> getMetrics();

  Future<List<Report>> getReports();
}
