import '../../domain/entities/corporate_sector_status.dart';
import '../models/corporate_sector_model.dart';

/// Fonte mock em memória para setores corporativos.
class CorporateSectorMockDatasource {
  CorporateSectorMockDatasource({Map<String, List<CorporateSectorModel>>? seed})
      : _sectorsByOrganization = {
          for (final entry in (seed ?? _defaultSeed).entries)
            entry.key: List<CorporateSectorModel>.from(entry.value),
        };

  static final Map<String, List<CorporateSectorModel>> _defaultSeed = {
    'org-mimeg': [
      CorporateSectorModel(
        id: 'sector-mimeg-comercial',
        organizationId: 'org-mimeg',
        name: 'Comercial',
        status: CorporateSectorStatus.active,
        createdAt: DateTime(2025, 1, 10),
      ),
      CorporateSectorModel(
        id: 'sector-mimeg-financeiro',
        organizationId: 'org-mimeg',
        name: 'Financeiro',
        status: CorporateSectorStatus.active,
        createdAt: DateTime(2025, 1, 12),
      ),
      CorporateSectorModel(
        id: 'sector-mimeg-operacoes',
        organizationId: 'org-mimeg',
        name: 'Operações',
        status: CorporateSectorStatus.active,
        createdAt: DateTime(2025, 2, 1),
      ),
    ],
    'org-hardytech': [
      CorporateSectorModel(
        id: 'sector-hardytech-engenharia',
        organizationId: 'org-hardytech',
        name: 'Engenharia',
        status: CorporateSectorStatus.active,
        createdAt: DateTime(2025, 1, 15),
      ),
      CorporateSectorModel(
        id: 'sector-hardytech-suporte',
        organizationId: 'org-hardytech',
        name: 'Suporte',
        status: CorporateSectorStatus.inactive,
        createdAt: DateTime(2025, 2, 5),
      ),
    ],
  };

  Map<String, List<CorporateSectorModel>> _sectorsByOrganization;

  Future<List<CorporateSectorModel>> fetchByOrganization(
    String organizationId,
  ) async {
    return List<CorporateSectorModel>.from(
      _sectorsByOrganization[organizationId] ?? const [],
    );
  }

  Future<CorporateSectorModel?> fetchById({
    required String organizationId,
    required String id,
  }) async {
    final sectors = _sectorsByOrganization[organizationId] ?? const [];
    for (final sector in sectors) {
      if (sector.id == id) return sector;
    }
    return null;
  }

  Future<CorporateSectorModel> insert({
    required String organizationId,
    required String name,
    CorporateSectorStatus status = CorporateSectorStatus.active,
  }) async {
    final model = CorporateSectorModel(
      id: 'sector_${DateTime.now().millisecondsSinceEpoch}',
      organizationId: organizationId,
      name: name.trim(),
      status: status,
      createdAt: DateTime.now(),
    );

    final current = List<CorporateSectorModel>.from(
      _sectorsByOrganization[organizationId] ?? const [],
    );
    current.add(model);
    _sectorsByOrganization = {
      ..._sectorsByOrganization,
      organizationId: current,
    };
    return model;
  }

  Future<CorporateSectorModel?> update(CorporateSectorModel model) async {
    final sectors = _sectorsByOrganization[model.organizationId];
    if (sectors == null) return null;

    final index = sectors.indexWhere((item) => item.id == model.id);
    if (index == -1) return null;

    final updated = List<CorporateSectorModel>.from(sectors);
    updated[index] = model;
    _sectorsByOrganization = {
      ..._sectorsByOrganization,
      model.organizationId: updated,
    };
    return model;
  }
}
