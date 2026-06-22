/// Hooks opcionais de observabilidade — wiring via bootstrap (Fase 6.8).
abstract final class ObservabilityHooks {
  static void Function({
    required String origin,
    required String message,
    Map<String, dynamic>? metadata,
  })? recordContextInconsistency;

  static void Function({
    required String origin,
    required String message,
    String type,
  })? recordRepositoryError;
}
