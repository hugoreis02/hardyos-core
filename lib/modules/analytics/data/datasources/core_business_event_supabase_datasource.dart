import '../../../../infrastructure/supabase/supabase.dart';
import '../models/core_business_event_model.dart';

/// Datasource Supabase para eventos de negócio centralizados.
class CoreBusinessEventSupabaseDatasource {
  CoreBusinessEventSupabaseDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _table = 'core_business_events';

  Future<CoreBusinessEventModel> insert({
    required String organizationId,
    required String userId,
    required CoreBusinessEventModel model,
  }) async {
    final response = await _client
        .from(_table)
        .insert(model.toInsertJson(organizationId, userId))
        .select()
        .single();

    return CoreBusinessEventModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<List<CoreBusinessEventModel>> fetchByOrganization(
    String organizationId,
  ) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('organization_id', organizationId)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(CoreBusinessEventModel.fromJson).toList(growable: false);
  }

  Future<List<CoreBusinessEventModel>> fetchByType(
    String organizationId,
    String eventType,
  ) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('organization_id', organizationId)
        .eq('event_type', eventType)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(CoreBusinessEventModel.fromJson).toList(growable: false);
  }

  Future<List<CoreBusinessEventModel>> fetchByEntity(
    String organizationId, {
    required String relatedEntityType,
    required String relatedEntityId,
  }) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('organization_id', organizationId)
        .eq('related_entity_type', relatedEntityType)
        .eq('related_entity_id', relatedEntityId)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(CoreBusinessEventModel.fromJson).toList(growable: false);
  }
}
