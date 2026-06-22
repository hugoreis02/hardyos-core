/// Motivo de bloqueio para exclusão com dependências.
enum AnalyticsDeleteBlockReason {
  indicatorHasEntries,
}

/// Resultado de operações de exclusão no Hardy Analytics.
class AnalyticsDeleteResult {
  const AnalyticsDeleteResult._({
    required this.success,
    this.blockReason,
  });

  const AnalyticsDeleteResult.success() : this._(success: true);

  const AnalyticsDeleteResult.notFound() : this._(success: false);

  const AnalyticsDeleteResult.blocked(AnalyticsDeleteBlockReason reason)
      : this._(success: false, blockReason: reason);

  final bool success;
  final AnalyticsDeleteBlockReason? blockReason;

  bool get isBlocked => blockReason != null;

  String get blockTitle => switch (blockReason) {
        AnalyticsDeleteBlockReason.indicatorHasEntries =>
          'Não é possível excluir este indicador',
        null => '',
      };

  String get blockMessage => switch (blockReason) {
        AnalyticsDeleteBlockReason.indicatorHasEntries =>
          'Existem lançamentos vinculados a ele.\n\n'
              'Remova os lançamentos antes de excluir o indicador.',
        null => '',
      };
}
