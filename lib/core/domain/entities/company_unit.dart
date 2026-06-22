/// Unidade organizacional (matriz ou filial).
class CompanyUnit {
  const CompanyUnit({
    required this.id,
    required this.name,
    required this.type,
  });

  final String id;
  final String name;
  final String type;

  static const String typeMatriz = 'matriz';

  CompanyUnit copyWith({
    String? id,
    String? name,
    String? type,
  }) {
    return CompanyUnit(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
    );
  }
}
