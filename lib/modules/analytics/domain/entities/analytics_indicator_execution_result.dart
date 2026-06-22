import 'analytics_daily_activity.dart';

/// Resultado agregado da execução de um indicador dinâmico.
class AnalyticsIndicatorExecutionResult {
  const AnalyticsIndicatorExecutionResult({
    required this.value,
    this.groupedValues = const {},
    this.series = const [],
  });

  final double value;
  final Map<String, double> groupedValues;
  final List<AnalyticsDailyActivity> series;

  factory AnalyticsIndicatorExecutionResult.empty() {
    return const AnalyticsIndicatorExecutionResult(value: 0);
  }
}
