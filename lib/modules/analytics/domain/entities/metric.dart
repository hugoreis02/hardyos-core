/// Métrica operacional exibida nos painéis do Hardy Analytics.
class Metric {
  const Metric({
    required this.id,
    required this.title,
    required this.value,
    this.variationPercent,
  });

  final String id;
  final String title;
  final String value;
  final double? variationPercent;
}
