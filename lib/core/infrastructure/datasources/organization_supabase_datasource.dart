import '../../../../infrastructure/supabase/supabase.dart';
import '../../domain/entities/organization_status.dart';
import '../../domain/entities/organization_type.dart';
import '../models/organization_model.dart';

/// Fonte Supabase para organizações do Core.
class OrganizationSupabaseDatasource {
  OrganizationSupabaseDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _organizationsTable = 'organizations';
  static const _unitsTable = 'organization_units';

  Future<List<OrganizationModel>> fetchAll() async {
    final response = await _client.from(_organizationsTable).select();
    final rows = List<Map<String, dynamic>>.from(response as List);
    final organizations = <OrganizationModel>[];

    for (final row in rows) {
      final units = await _fetchUnits(row['id'] as String);
      organizations.add(OrganizationModel.fromJson(row, units: units));
    }

    return organizations;
  }

  Future<OrganizationModel?> fetchById(String id) async {
    final response = await _client
        .from(_organizationsTable)
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;

    final row = Map<String, dynamic>.from(response as Map);
    final units = await _fetchUnits(id);
    return OrganizationModel.fromJson(row, units: units);
  }

  Future<List<OrganizationModel>> fetchByOrganizationId(
    String organizationId,
  ) async {
    final organization = await fetchById(organizationId);
    if (organization == null) return const [];
    return [organization];
  }

  Future<OrganizationModel> insert({
    required OrganizationType type,
    required String document,
    required String name,
    String? tradeName,
    OrganizationStatus status = OrganizationStatus.active,
  }) async {
    final model = OrganizationModel(
      id: '',
      type: type,
      document: document.trim(),
      name: name.trim(),
      tradeName: tradeName?.trim().isEmpty ?? true ? null : tradeName?.trim(),
      status: status,
      units: const [],
    );

    final response = await _client
        .from(_organizationsTable)
        .insert(model.toInsertJson())
        .select()
        .single();

    final row = Map<String, dynamic>.from(response as Map);
    final organizationId = row['id'] as String;

    final unitResponse = await _client
        .from(_unitsTable)
        .insert({
          'organization_id': organizationId,
          'name': 'Unidade Principal',
          'type': 'matriz',
        })
        .select()
        .single();

    final unitRow = Map<String, dynamic>.from(unitResponse as Map);
    final units = [CompanyUnitModel.fromJson(unitRow)];

    return OrganizationModel.fromJson(row, units: units);
  }

  Future<OrganizationModel?> update(OrganizationModel model) async {
    final response = await _client
        .from(_organizationsTable)
        .update(model.toUpdateJson())
        .eq('id', model.id)
        .select()
        .maybeSingle();

    if (response == null) return null;

    final row = Map<String, dynamic>.from(response as Map);
    final units = await _fetchUnits(model.id);
    return OrganizationModel.fromJson(row, units: units);
  }

  Future<List<CompanyUnitModel>> _fetchUnits(String organizationId) async {
    final response = await _client
        .from(_unitsTable)
        .select()
        .eq('organization_id', organizationId);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows.map(CompanyUnitModel.fromJson).toList(growable: false);
  }
}
