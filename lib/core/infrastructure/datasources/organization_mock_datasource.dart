import '../../domain/entities/company_unit.dart';
import '../../domain/entities/organization_status.dart';
import '../../domain/entities/organization_type.dart';
import '../models/organization_model.dart';

/// Fonte mock em memória para organizações (fallback sem Supabase).
class OrganizationMockDatasource {
  OrganizationMockDatasource({List<OrganizationModel>? seed})
      : _organizations = List<OrganizationModel>.from(
          seed ?? _defaultSeed,
        );

  static final List<OrganizationModel> _defaultSeed = [
    const OrganizationModel(
      id: 'org-mimeg',
      type: OrganizationType.pj,
      document: '12.345.678/0001-90',
      name: 'MIMEG Indústria Ltda',
      tradeName: 'MIMEG',
      status: OrganizationStatus.active,
      units: [
        CompanyUnitModel(
          id: 'unit-mimeg-matriz',
          organizationId: 'org-mimeg',
          name: 'Unidade Principal',
          type: CompanyUnit.typeMatriz,
        ),
      ],
    ),
    const OrganizationModel(
      id: 'org-hardytech',
      type: OrganizationType.pj,
      document: '98.765.432/0001-10',
      name: 'Hardytech Tecnologia Ltda',
      tradeName: 'Hardytech',
      status: OrganizationStatus.active,
      units: [
        CompanyUnitModel(
          id: 'unit-hardytech-matriz',
          organizationId: 'org-hardytech',
          name: 'Unidade Principal',
          type: CompanyUnit.typeMatriz,
        ),
      ],
    ),
  ];

  final List<OrganizationModel> _organizations;

  Future<List<OrganizationModel>> fetchAll() async {
    return List<OrganizationModel>.from(_organizations);
  }

  Future<OrganizationModel?> fetchById(String id) async {
    for (final organization in _organizations) {
      if (organization.id == id) return organization;
    }
    return null;
  }

  Future<OrganizationModel> insert({
    required OrganizationType type,
    required String document,
    required String name,
    String? tradeName,
    OrganizationStatus status = OrganizationStatus.active,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final organizationId = 'org_$timestamp';
    final model = OrganizationModel(
      id: organizationId,
      type: type,
      document: document.trim(),
      name: name.trim(),
      tradeName: tradeName?.trim().isEmpty ?? true ? null : tradeName?.trim(),
      status: status,
      units: [
        CompanyUnitModel(
          id: 'unit_$timestamp',
          organizationId: organizationId,
          name: 'Unidade Principal',
          type: CompanyUnit.typeMatriz,
        ),
      ],
    );
    _organizations.add(model);
    return model;
  }

  Future<OrganizationModel?> update(OrganizationModel model) async {
    final index = _organizations.indexWhere((item) => item.id == model.id);
    if (index == -1) return null;
    _organizations[index] = model;
    return model;
  }
}
