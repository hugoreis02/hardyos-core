/// Status operacional de um usuário organizacional.
enum OrganizationUserStatus {
  active,
  inactive,
}

/// Rótulos visuais para [OrganizationUserStatus].
extension OrganizationUserStatusLabel on OrganizationUserStatus {
  String get label => switch (this) {
        OrganizationUserStatus.active => 'Ativo',
        OrganizationUserStatus.inactive => 'Inativo',
      };
}
