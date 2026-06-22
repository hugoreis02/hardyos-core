import '../../domain/entities/report.dart';

/// Modelo de dados de [Report] para a camada de dados.
class ReportModel {
  const ReportModel({
    required this.id,
    required this.title,
    required this.description,
    required this.generatedAt,
    required this.status,
  });

  final String id;
  final String title;
  final String description;
  final DateTime generatedAt;
  final String status;

  Report toEntity() => Report(
        id: id,
        title: title,
        description: description,
        generatedAt: generatedAt,
        status: status,
      );
}
