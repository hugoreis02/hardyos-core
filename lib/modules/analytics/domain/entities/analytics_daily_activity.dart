/// Contagem diária de eventos do Hardy Analytics (Fase 7.2).
class AnalyticsDailyActivity {
  const AnalyticsDailyActivity({
    required this.date,
    required this.count,
  });

  /// Dia calendário (UTC, hora zerada).
  final DateTime date;
  final int count;
}
