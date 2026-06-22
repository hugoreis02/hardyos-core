/// Status operacional de um usuário do Core.
enum UserStatus {
  active,
  inactive,
}

extension UserStatusCodec on UserStatus {
  String get value => name;

  static UserStatus fromValue(String value) {
    return UserStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => UserStatus.active,
    );
  }
}

extension UserStatusLabel on UserStatus {
  String get label => switch (this) {
        UserStatus.active => 'Ativo',
        UserStatus.inactive => 'Inativo',
      };
}
