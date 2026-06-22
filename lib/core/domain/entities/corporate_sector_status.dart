/// Status operacional de um setor corporativo.
enum CorporateSectorStatus {
  active,
  inactive,
}

extension CorporateSectorStatusCodec on CorporateSectorStatus {
  String get value => name;

  static CorporateSectorStatus fromValue(String value) {
    return CorporateSectorStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => CorporateSectorStatus.active,
    );
  }
}

extension CorporateSectorStatusLabel on CorporateSectorStatus {
  String get label => switch (this) {
        CorporateSectorStatus.active => 'Ativo',
        CorporateSectorStatus.inactive => 'Inativo',
      };
}
