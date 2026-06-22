import '../../domain/entities/analytics_event.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/analytics_indicator_entry.dart';
import '../../domain/entities/indicator_unit.dart';
import '../../domain/entities/metric.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../domain/results/analytics_delete_result.dart';
import '../datasources/analytics_supabase_datasource.dart';
import '../models/analytics_event_model.dart';
import '../models/analytics_indicator_entry_model.dart';
import '../models/analytics_indicator_model.dart';

/// Implementação Supabase do [AnalyticsRepository] — sem estado global em memória.
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl({
    required bool useSupabase,
    required String? Function() organizationIdProvider,
    AnalyticsSupabaseDatasource? supabaseDatasource,
  })  : _useSupabase = useSupabase,
        _organizationIdProvider = organizationIdProvider,
        _supabaseDatasource =
            supabaseDatasource ?? AnalyticsSupabaseDatasource();

  final bool _useSupabase;
  final String? Function() _organizationIdProvider;
  final AnalyticsSupabaseDatasource _supabaseDatasource;

  String? get _organizationId => _organizationIdProvider()?.trim();

  @override
  Future<List<AnalyticsIndicator>> getIndicators() async {
    final organizationId = _organizationId;
    if (!_useSupabase || organizationId == null || organizationId.isEmpty) {
      return const [];
    }

    final models =
        await _supabaseDatasource.fetchIndicators(organizationId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<AnalyticsIndicator> createIndicator({
    required String name,
    required String description,
    required String sectorId,
    required IndicatorUnit unit,
  }) async {
    final organizationId = _requireOrganizationId('createIndicator');
    final model = await _supabaseDatasource.insertIndicator(
      organizationId: organizationId,
      name: name,
      description: description,
      sectorId: sectorId,
      unit: unit,
    );
    return model.toEntity();
  }

  @override
  Future<AnalyticsIndicator?> updateIndicator(
    AnalyticsIndicator indicator,
  ) async {
    final organizationId = _requireOrganizationId('updateIndicator');
    final updated = await _supabaseDatasource.updateIndicator(
      organizationId: organizationId,
      model: AnalyticsIndicatorModel.fromEntity(
        indicator.copyWith(updatedAt: DateTime.now()),
      ),
    );
    return updated?.toEntity();
  }

  @override
  Future<AnalyticsDeleteResult> deleteIndicator(String id) async {
    final organizationId = _requireOrganizationId('deleteIndicator');

    if (!await _supabaseDatasource.indicatorExists(organizationId, id)) {
      return const AnalyticsDeleteResult.notFound();
    }

    if (await _supabaseDatasource.hasEntriesForIndicator(organizationId, id)) {
      return const AnalyticsDeleteResult.blocked(
        AnalyticsDeleteBlockReason.indicatorHasEntries,
      );
    }

    await _supabaseDatasource.deleteIndicator(organizationId, id);
    return const AnalyticsDeleteResult.success();
  }

  @override
  Future<List<AnalyticsIndicatorEntry>> getEntries() async {
    final organizationId = _organizationId;
    if (!_useSupabase || organizationId == null || organizationId.isEmpty) {
      return const [];
    }

    final models = await _supabaseDatasource.fetchEntries(organizationId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<AnalyticsIndicatorEntry> createEntry({
    required String indicatorId,
    required String period,
    required double actualValue,
    double? targetValue,
    String? notes,
  }) async {
    final organizationId = _requireOrganizationId('createEntry');
    final now = DateTime.now();
    final model = AnalyticsIndicatorEntryModel(
      id: '',
      indicatorId: indicatorId,
      period: period.trim(),
      actualValue: actualValue,
      targetValue: targetValue,
      notes: notes?.trim().isEmpty ?? true ? null : notes?.trim(),
      createdAt: now,
      updatedAt: now,
    );

    final saved = await _supabaseDatasource.insertEntry(
      organizationId: organizationId,
      model: model,
    );
    return saved.toEntity();
  }

  @override
  Future<AnalyticsIndicatorEntry?> updateEntry(
    AnalyticsIndicatorEntry entry,
  ) async {
    final organizationId = _requireOrganizationId('updateEntry');
    final updated = await _supabaseDatasource.updateEntry(
      organizationId: organizationId,
      model: AnalyticsIndicatorEntryModel.fromEntity(
        entry.copyWith(updatedAt: DateTime.now()),
      ),
    );
    return updated?.toEntity();
  }

  @override
  Future<bool> deleteEntry(String id) async {
    final organizationId = _requireOrganizationId('deleteEntry');
    return _supabaseDatasource.deleteEntry(organizationId, id);
  }

  @override
  Future<AnalyticsEvent> createEvent({
    required String organizationId,
    required String userId,
    required String eventType,
    String? title,
    String? description,
    Map<String, dynamic> payload = const {},
  }) async {
    if (!_useSupabase) {
      throw StateError('Supabase não configurado para Hardy Analytics.');
    }

    final model = AnalyticsEventModel(
      id: '',
      organizationId: organizationId,
      userId: userId,
      eventType: eventType,
      title: title,
      description: description,
      payload: payload,
      createdAt: DateTime.now(),
    );

    final saved = await _supabaseDatasource.insertEvent(model);
    return saved.toEntity();
  }

  @override
  Future<List<AnalyticsEvent>> getEventsByOrganization(
    String organizationId,
  ) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];

    final models =
        await _supabaseDatasource.fetchEventsByOrganization(organizationId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<Metric>> getMetrics() async => const [];

  @override
  Future<List<Report>> getReports() async => const [];

  String _requireOrganizationId(String operation) {
    if (!_useSupabase) {
      throw StateError('Supabase não configurado ($operation).');
    }

    final organizationId = _organizationId;
    if (organizationId == null || organizationId.isEmpty) {
      throw StateError(
        'organization_id indisponível para Hardy Analytics ($operation).',
      );
    }
    return organizationId;
  }
}
