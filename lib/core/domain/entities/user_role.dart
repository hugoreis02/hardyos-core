/// Perfil informativo de um usuário do Core.
enum UserRole {
  master('master'),
  admin('admin'),
  user('user');

  const UserRole(this.value);

  final String value;

  String get label => switch (this) {
        UserRole.master => 'Master',
        UserRole.admin => 'Admin',
        UserRole.user => 'Usuário',
      };

  static UserRole fromValue(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.user,
    );
  }
}
