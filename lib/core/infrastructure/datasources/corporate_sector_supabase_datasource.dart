import '../../../../infrastructure/supabase/supabase.dart';
import '../../domain/entities/corporate_sector_status.dart';
import '../models/corporate_sector_model.dart';

/// Fonte Supabase para setores corporativos do Core.
class CorporateSectorSupabaseDatasource {
  CorporateSectorSupabaseDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _table = 'corporate_sectors';

  Future<List<CorporateSectorModel>> fetchByOrganization(
    String organizationId,
  ) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('organization_id', organizationId);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(CorporateSectorModel.fromJson).toList(growable: false);
  }

  Future<CorporateSectorModel?> fetchById({
    required String organizationId,
    required String id,
  }) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('organization_id', organizationId)
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return CorporateSectorModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<CorporateSectorModel> insert({
    required String organizationId,
    required String name,
    CorporateSectorStatus status = CorporateSectorStatus.active,
  }) async {
    final model = CorporateSectorModel(
      id: '',
      organizationId: organizationId,
      name: name.trim(),
      status: status,
      createdAt: DateTime.now(),
    );

    final response = await _client
        .from(_table)
        .insert(model.toInsertJson())
        .select()
        .single();

    return CorporateSectorModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<CorporateSectorModel?> update(CorporateSectorModel model) async {
    final response = await _client
        .from(_table)
        .update(model.toUpdateJson())
        .eq('organization_id', model.organizationId)
        .eq('id', model.id)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return CorporateSectorModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }
}
