import 'company_unit.dart';
import 'organization_status.dart';
import 'organization_type.dart';

/// Organização cadastrada no HardyOS (PF ou PJ).
class Organization {
  const Organization({
    required this.id,
    required this.type,
    required this.document,
    required this.name,
    this.tradeName,
    required this.status,
    required this.units,
  });

  final String id;
  final OrganizationType type;
  final String document;
  final String name;
  final String? tradeName;
  final OrganizationStatus status;
  final List<CompanyUnit> units;

  String get displayName {
    if (type == OrganizationType.pj &&
        tradeName != null &&
        tradeName!.trim().isNotEmpty) {
      return tradeName!;
    }
    return name;
  }

  CompanyUnit? get mainUnit {
    for (final unit in units) {
      if (unit.type == CompanyUnit.typeMatriz) return unit;
    }
    return units.isEmpty ? null : units.first;
  }

  Organization copyWith({
    String? id,
    OrganizationType? type,
    String? document,
    String? name,
    String? tradeName,
    OrganizationStatus? status,
    List<CompanyUnit>? units,
    bool clearTradeName = false,
  }) {
    return Organization(
      id: id ?? this.id,
      type: type ?? this.type,
      document: document ?? this.document,
      name: name ?? this.name,
      tradeName: clearTradeName ? null : (tradeName ?? this.tradeName),
      status: status ?? this.status,
      units: units ?? this.units,
    );
  }
}

typedef Company = Organization;
