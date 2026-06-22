/// Exceções controladas da camada de infraestrutura Supabase do HardyOS.
class HardyOsSupabaseException implements Exception {
  HardyOsSupabaseException(this.message);

  HardyOsSupabaseException.notInitialized()
      : message =
            'HardyOsSupabaseClient não foi inicializado. '
            'Chame HardyOsSupabaseClient.instance.initialize() antes do uso.';

  HardyOsSupabaseException.missingConfiguration(String detail)
      : message = 'Configuração Supabase inválida: $detail';

  final String message;

  @override
  String toString() => 'HardyOsSupabaseException: $message';
}
