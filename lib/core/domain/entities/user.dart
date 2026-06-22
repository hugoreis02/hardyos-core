/// Usuário do Core HardyOS (identidade global).
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.authUserId,
  });

  final String id;
  final String name;
  final String email;
  final DateTime createdAt;

  /// Vínculo com Supabase Auth (`auth.uid()`) — obrigatório em produção com RLS.
  final String? authUserId;

  User copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
    String? authUserId,
    bool clearAuthUserId = false,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      authUserId: clearAuthUserId ? null : (authUserId ?? this.authUserId),
    );
  }
}
