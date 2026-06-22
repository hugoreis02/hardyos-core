import '../../domain/entities/metric.dart';

/// Modelo de dados de [Metric] para a camada de dados.
class MetricModel {
  const MetricModel({
    required this.id,
    required this.title,
    required this.value,
    this.variationPercent,
  });

  final String id;
  final String title;
  final String value;
  final double? variationPercent;

  Metric toEntity() => Metric(
        id: id,
        title: title,
        value: value,
        variationPercent: variationPercent,
      );
}
