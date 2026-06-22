import 'indicator_unit.dart';

/// Indicador dinâmico vinculado a um setor do Hardy Analytics.
class AnalyticsIndicator {
  const AnalyticsIndicator({
    required this.id,
    required this.name,
    required this.description,
    required this.sectorId,
    required this.unit,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String sectorId;
  final IndicatorUnit unit;
  final DateTime createdAt;
  final DateTime updatedAt;

  AnalyticsIndicator copyWith({
    String? id,
    String? name,
    String? description,
    String? sectorId,
    IndicatorUnit? unit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnalyticsIndicator(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sectorId: sectorId ?? this.sectorId,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
