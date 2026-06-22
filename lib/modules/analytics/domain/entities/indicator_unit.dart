/// Unidade de medida de um indicador do Hardy Analytics.
enum IndicatorUnit {
  number,
  percentage,
  currency,
  hours,
  days,
  quantity;

  static IndicatorUnit fromValue(String value) => switch (value) {
        'percentage' => IndicatorUnit.percentage,
        'currency' => IndicatorUnit.currency,
        'hours' => IndicatorUnit.hours,
        'days' => IndicatorUnit.days,
        'quantity' => IndicatorUnit.quantity,
        _ => IndicatorUnit.number,
      };
}

/// Rótulos amigáveis para [IndicatorUnit].
extension IndicatorUnitLabel on IndicatorUnit {
  String get label => switch (this) {
        IndicatorUnit.number => 'Número',
        IndicatorUnit.percentage => 'Percentual (%)',
        IndicatorUnit.currency => 'Moeda (R\$)',
        IndicatorUnit.hours => 'Horas',
        IndicatorUnit.days => 'Dias',
        IndicatorUnit.quantity => 'Quantidade',
      };

  String get value => switch (this) {
        IndicatorUnit.number => 'number',
        IndicatorUnit.percentage => 'percentage',
        IndicatorUnit.currency => 'currency',
        IndicatorUnit.hours => 'hours',
        IndicatorUnit.days => 'days',
        IndicatorUnit.quantity => 'quantity',
      };
}
