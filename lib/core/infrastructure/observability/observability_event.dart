/// Tipos de eventos internos padronizados do ecossistema HardyOS.
enum ObservabilityEventType {
  systemStart,
  authLogin,
  authLogout,
  organizationChanged,
  repositoryError,
  healthCheckFailure,
}

/// Evento interno de observabilidade (sem integração externa nesta fase).
class ObservabilityEvent {
  ObservabilityEvent({
    required this.type,
    required this.message,
    required this.origin,
    DateTime? timestamp,
    this.metadata = const {},
  }) : timestamp = timestamp ?? DateTime.now().toUtc();

  final ObservabilityEventType type;
  final String message;
  final String origin;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  String get typeLabel => type.name;
}
