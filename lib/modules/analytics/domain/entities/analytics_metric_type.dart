/// Tipo de agregação de um indicador dinâmico.
enum AnalyticsMetricType {
  count('count'),
  sum('sum'),
  avg('avg'),
  rate('rate');

  const AnalyticsMetricType(this.value);

  final String value;

  static AnalyticsMetricType fromValue(String value) => switch (value) {
        'sum' => AnalyticsMetricType.sum,
        'avg' => AnalyticsMetricType.avg,
        'rate' => AnalyticsMetricType.rate,
        _ => AnalyticsMetricType.count,
      };
}

extension AnalyticsMetricTypeLabel on AnalyticsMetricType {
  String get label => switch (this) {
        AnalyticsMetricType.count => 'Contagem',
        AnalyticsMetricType.sum => 'Soma',
        AnalyticsMetricType.avg => 'Média',
        AnalyticsMetricType.rate => 'Taxa',
      };
}
