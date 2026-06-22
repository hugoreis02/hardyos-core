/// Lançamento histórico de valor de um indicador do Hardy Analytics.
class AnalyticsIndicatorEntry {
  const AnalyticsIndicatorEntry({
    required this.id,
    required this.indicatorId,
    required this.period,
    required this.actualValue,
    this.targetValue,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String indicatorId;
  final String period;
  final double actualValue;
  final double? targetValue;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  AnalyticsIndicatorEntry copyWith({
    String? id,
    String? indicatorId,
    String? period,
    double? actualValue,
    double? targetValue,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearTargetValue = false,
    bool clearNotes = false,
  }) {
    return AnalyticsIndicatorEntry(
      id: id ?? this.id,
      indicatorId: indicatorId ?? this.indicatorId,
      period: period ?? this.period,
      actualValue: actualValue ?? this.actualValue,
      targetValue: clearTargetValue ? null : (targetValue ?? this.targetValue),
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
