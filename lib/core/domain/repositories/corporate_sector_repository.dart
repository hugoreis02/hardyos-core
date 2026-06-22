import '../entities/corporate_sector.dart';
import '../entities/corporate_sector_status.dart';

/// Contrato de persistência de setores corporativos do Core.
abstract class CorporateSectorRepository {
  Future<CorporateSector> create({
    required String organizationId,
    required String name,
    CorporateSectorStatus status,
  });

  Future<CorporateSector?> getById({
    required String organizationId,
    required String id,
  });

  Future<List<CorporateSector>> listByOrganization(String organizationId);

  Future<CorporateSector?> update(CorporateSector sector);
}
