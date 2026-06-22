import '../../../../infrastructure/supabase/supabase.dart';
import '../models/analytics_event_model.dart';
import '../models/analytics_indicator_entry_model.dart';
import '../models/analytics_indicator_model.dart';
import '../../domain/entities/indicator_unit.dart';

/// Fonte Supabase do Hardy Analytics — sem estado global em memória.
class AnalyticsSupabaseDatasource {
  AnalyticsSupabaseDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _eventsTable = 'analytics_events';
  static const _indicatorsTable = 'analytics_indicators';
  static const _entriesTable = 'analytics_indicator_entries';

  Future<AnalyticsEventModel> insertEvent(AnalyticsEventModel model) async {
    final response = await _client
        .from(_eventsTable)
        .insert(model.toInsertJson())
        .select()
        .single();

    return AnalyticsEventModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<List<AnalyticsEventModel>> fetchEventsByOrganization(
    String organizationId,
  ) async {
    final response = await _client
        .from(_eventsTable)
        .select()
        .eq('organization_id', organizationId)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(AnalyticsEventModel.fromJson).toList(growable: false);
  }

  Future<List<AnalyticsIndicatorModel>> fetchIndicators(
    String organizationId,
  ) async {
    final response = await _client
        .from(_indicatorsTable)
        .select()
        .eq('organization_id', organizationId)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(AnalyticsIndicatorModel.fromJson).toList(growable: false);
  }

  Future<AnalyticsIndicatorModel> insertIndicator({
    required String organizationId,
    required String name,
    required String description,
    required String sectorId,
    required IndicatorUnit unit,
  }) async {
    final model = AnalyticsIndicatorModel(
      id: '',
      name: name.trim(),
      description: description.trim(),
      sectorId: sectorId,
      unit: unit,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final response = await _client
        .from(_indicatorsTable)
        .insert(model.toInsertJson(organizationId))
        .select()
        .single();

    return AnalyticsIndicatorModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<AnalyticsIndicatorModel?> updateIndicator({
    required String organizationId,
    required AnalyticsIndicatorModel model,
  }) async {
    final response = await _client
        .from(_indicatorsTable)
        .update(model.toUpdateJson(organizationId))
        .eq('organization_id', organizationId)
        .eq('id', model.id)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return AnalyticsIndicatorModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<bool> indicatorExists(String organizationId, String id) async {
    final response = await _client
        .from(_indicatorsTable)
        .select('id')
        .eq('organization_id', organizationId)
        .eq('id', id)
        .maybeSingle();
    return response != null;
  }

  Future<bool> deleteIndicator(String organizationId, String id) async {
    await _client
        .from(_indicatorsTable)
        .delete()
        .eq('organization_id', organizationId)
        .eq('id', id);
    return true;
  }

  Future<bool> hasEntriesForIndicator(
    String organizationId,
    String indicatorId,
  ) async {
    final response = await _client
        .from(_entriesTable)
        .select('id')
        .eq('organization_id', organizationId)
        .eq('indicator_id', indicatorId)
        .limit(1)
        .maybeSingle();
    return response != null;
  }

  Future<List<AnalyticsIndicatorEntryModel>> fetchEntries(
    String organizationId,
  ) async {
    final response = await _client
        .from(_entriesTable)
        .select()
        .eq('organization_id', organizationId)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(AnalyticsIndicatorEntryModel.fromJson).toList(growable: false);
  }

  Future<AnalyticsIndicatorEntryModel> insertEntry({
    required String organizationId,
    required AnalyticsIndicatorEntryModel model,
  }) async {
    final response = await _client
        .from(_entriesTable)
        .insert(model.toInsertJson(organizationId))
        .select()
        .single();

    return AnalyticsIndicatorEntryModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<AnalyticsIndicatorEntryModel?> updateEntry({
    required String organizationId,
    required AnalyticsIndicatorEntryModel model,
  }) async {
    final response = await _client
        .from(_entriesTable)
        .update(model.toUpdateJson(organizationId))
        .eq('organization_id', organizationId)
        .eq('id', model.id)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return AnalyticsIndicatorEntryModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<bool> deleteEntry(String organizationId, String id) async {
    await _client
        .from(_entriesTable)
        .delete()
        .eq('organization_id', organizationId)
        .eq('id', id);
    return true;
  }
}
