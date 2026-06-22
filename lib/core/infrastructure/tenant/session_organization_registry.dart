/// Organizações permitidas na sessão autenticada (infraestrutura).
abstract final class SessionOrganizationRegistry {
  static Set<String> allowedOrganizationIds = {};

  static void setAllowedOrganizations(Iterable<String> organizationIds) {
    allowedOrganizationIds = organizationIds.toSet();
  }

  static void registerOrganization(String organizationId) {
    if (organizationId.isEmpty) return;
    allowedOrganizationIds = {...allowedOrganizationIds, organizationId};
  }

  static void clear() {
    allowedOrganizationIds = {};
  }

  static bool isAllowed(String organizationId) {
    if (allowedOrganizationIds.isEmpty) return false;
    return allowedOrganizationIds.contains(organizationId);
  }
}
