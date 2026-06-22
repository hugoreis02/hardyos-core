/// Relatório analítico gerado pelo Hardy Analytics.
class Report {
  const Report({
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
}
