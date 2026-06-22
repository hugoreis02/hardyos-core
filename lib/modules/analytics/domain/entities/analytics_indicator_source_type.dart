/// Fonte de dados de um indicador dinâmico.
enum AnalyticsIndicatorSourceType {
  analyticsEvents('analytics_events'),
  futureSources('future_sources');

  const AnalyticsIndicatorSourceType(this.value);

  final String value;

  static AnalyticsIndicatorSourceType fromValue(String value) =>
      switch (value) {
        'future_sources' => AnalyticsIndicatorSourceType.futureSources,
        _ => AnalyticsIndicatorSourceType.analyticsEvents,
      };
}

extension AnalyticsIndicatorSourceTypeLabel on AnalyticsIndicatorSourceType {
  String get label => switch (this) {
        AnalyticsIndicatorSourceType.analyticsEvents => 'Eventos Analytics',
        AnalyticsIndicatorSourceType.futureSources => 'Fontes futuras',
      };
}
