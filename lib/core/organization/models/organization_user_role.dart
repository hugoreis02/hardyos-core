/// Perfil informativo de um usuário organizacional.
///
/// Nesta fase não há regras de permissão ou autorização.
enum OrganizationUserRole {
  master('master'),
  admin('admin'),
  user('user');

  const OrganizationUserRole(this.value);

  final String value;

  String get label => switch (this) {
        OrganizationUserRole.master => 'Master',
        OrganizationUserRole.admin => 'Admin',
        OrganizationUserRole.user => 'Usuário',
      };

  static OrganizationUserRole fromValue(String value) {
    return OrganizationUserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => OrganizationUserRole.user,
    );
  }
}
