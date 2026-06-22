/// Tipos de ação auditáveis do Core (infraestrutura).
enum CoreAuditActionType {
  organizationCreated('organization.created'),
  organizationUpdated('organization.updated'),
  userCreated('user.created'),
  userUpdated('user.updated'),
  userAuthLinked('user.auth_linked'),
  sectorCreated('sector.created'),
  sectorUpdated('sector.updated'),
  membershipLinked('membership.linked'),
  membershipUpdated('membership.updated'),
  activeOrganizationChanged('context.active_organization_changed');

  const CoreAuditActionType(this.value);

  final String value;
}

/// Entidades auditáveis do Core (infraestrutura).
enum CoreAuditEntityType {
  organization('organization'),
  user('user'),
  corporateSector('corporate_sector'),
  membership('membership'),
  context('context');

  const CoreAuditEntityType(this.value);

  final String value;
}
