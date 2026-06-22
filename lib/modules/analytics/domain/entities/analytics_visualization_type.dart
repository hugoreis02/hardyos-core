import 'package:flutter/material.dart';

/// Tipo de visualização de um indicador dinâmico.
enum AnalyticsVisualizationType {
  number('number'),
  pie('pie'),
  bar('bar'),
  line('line');

  const AnalyticsVisualizationType(this.value);

  final String value;

  static AnalyticsVisualizationType fromValue(String value) => switch (value) {
        'pie' => AnalyticsVisualizationType.pie,
        'bar' => AnalyticsVisualizationType.bar,
        'line' => AnalyticsVisualizationType.line,
        _ => AnalyticsVisualizationType.number,
      };
}

extension AnalyticsVisualizationTypeLabel on AnalyticsVisualizationType {
  String get label => switch (this) {
        AnalyticsVisualizationType.number => 'Número (KPI)',
        AnalyticsVisualizationType.pie => 'Pizza',
        AnalyticsVisualizationType.bar => 'Barras',
        AnalyticsVisualizationType.line => 'Linha',
      };

  IconData get icon => switch (this) {
        AnalyticsVisualizationType.number => Icons.pin_outlined,
        AnalyticsVisualizationType.pie => Icons.pie_chart_outline,
        AnalyticsVisualizationType.bar => Icons.bar_chart,
        AnalyticsVisualizationType.line => Icons.show_chart,
      };
}
