import 'corporate_sector_status.dart';

/// Setor corporativo vinculado a uma organização.
class CorporateSector {
  const CorporateSector({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String name;
  final CorporateSectorStatus status;
  final DateTime createdAt;

  String get companyId => organizationId;

  bool get isActive => status == CorporateSectorStatus.active;

  CorporateSector copyWith({
    String? id,
    String? organizationId,
    String? name,
    CorporateSectorStatus? status,
    DateTime? createdAt,
  }) {
    return CorporateSector(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      name: name ?? this.name,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
