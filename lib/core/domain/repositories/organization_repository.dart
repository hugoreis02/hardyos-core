import '../entities/organization.dart';
import '../entities/organization_status.dart';
import '../entities/organization_type.dart';

/// Contrato de persistência de organizações do Core.
abstract class OrganizationRepository {
  Future<Organization> create({
    required OrganizationType type,
    required String document,
    required String name,
    String? tradeName,
    OrganizationStatus status = OrganizationStatus.active,
  });

  Future<Organization?> getById(String id);

  /// Retorna a organização quando o [organizationId] existe.
  Future<List<Organization>> listByOrganization(String organizationId);

  /// Lista todas as organizações (escopo administrativo inicial).
  Future<List<Organization>> listAll();

  Future<Organization?> update(Organization organization);
}
