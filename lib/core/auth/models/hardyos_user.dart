/// Papéis de usuário do HardyOS (preparação para permissões futuras).
enum HardyOsUserRole {
  master('master'),
  admin('admin'),
  user('user');

  const HardyOsUserRole(this.value);

  final String value;

  static HardyOsUserRole fromValue(String value) {
    return HardyOsUserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => HardyOsUserRole.user,
    );
  }
}

/// Usuário do HardyOS — mock em memória nesta fase.
class HardyOsUser {
  const HardyOsUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final HardyOsUserRole role;

  bool get isMaster => role == HardyOsUserRole.master;

  /// Usuário Master padrão para acesso rápido sem autenticação real.
  static const HardyOsUser masterDefault = HardyOsUser(
    id: 'master-001',
    name: 'Usuário Master',
    email: 'master@hardyos.local',
    role: HardyOsUserRole.master,
  );

  HardyOsUser copyWith({
    String? id,
    String? name,
    String? email,
    HardyOsUserRole? role,
  }) {
    return HardyOsUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }
}
