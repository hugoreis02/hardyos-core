/// Tipo de organização no HardyOS.
enum OrganizationType {
  pf,
  pj,
}

extension OrganizationTypeCodec on OrganizationType {
  String get value => name;

  static OrganizationType fromValue(String value) {
    return OrganizationType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => OrganizationType.pj,
    );
  }
}

extension OrganizationTypeLabel on OrganizationType {
  String get label => switch (this) {
        OrganizationType.pf => 'Pessoa Física',
        OrganizationType.pj => 'Pessoa Jurídica',
      };

  String get shortLabel => switch (this) {
        OrganizationType.pf => 'PF',
        OrganizationType.pj => 'PJ',
      };

  String get documentLabel => switch (this) {
        OrganizationType.pf => 'CPF',
        OrganizationType.pj => 'CNPJ',
      };
}
