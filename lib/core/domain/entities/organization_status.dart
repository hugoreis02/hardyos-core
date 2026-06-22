/// Status operacional da organização.
enum OrganizationStatus {
  active,
  inactive,
}

extension OrganizationStatusCodec on OrganizationStatus {
  String get value => name;

  static OrganizationStatus fromValue(String value) {
    return OrganizationStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => OrganizationStatus.active,
    );
  }
}

extension OrganizationStatusLabel on OrganizationStatus {
  String get label => switch (this) {
        OrganizationStatus.active => 'Ativa',
        OrganizationStatus.inactive => 'Inativa',
      };
}
