import 'supabase_exception.dart';

/// Configuração de conexão Supabase carregada a partir de variáveis de ambiente.
///
/// Variáveis suportadas (via `--dart-define` ou CI):
/// - `SUPABASE_URL`
/// - `SUPABASE_ANON_KEY`
abstract final class SupabaseConfig {
  static const String urlKey = 'SUPABASE_URL';
  static const String anonKeyKey = 'SUPABASE_ANON_KEY';

  /// Carrega configuração obrigatória ou lança [HardyOsSupabaseException].
  static SupabaseConfigValues fromEnvironment() {
    const url = String.fromEnvironment(urlKey);
    const anonKey = String.fromEnvironment(anonKeyKey);

    if (url.isEmpty) {
      throw HardyOsSupabaseException.missingConfiguration(
        '$urlKey não definida. Use --dart-define=$urlKey=<url>.',
      );
    }

    if (anonKey.isEmpty) {
      throw HardyOsSupabaseException.missingConfiguration(
        '$anonKeyKey não definida. Use --dart-define=$anonKeyKey=<key>.',
      );
    }

    return const SupabaseConfigValues(url: url, anonKey: anonKey);
  }

  /// Indica se as variáveis de ambiente estão presentes.
  static bool get isConfigured {
    const url = String.fromEnvironment(urlKey);
    const anonKey = String.fromEnvironment(anonKeyKey);
    return url.isNotEmpty && anonKey.isNotEmpty;
  }
}

/// Valores imutáveis de configuração Supabase.
class SupabaseConfigValues {
  const SupabaseConfigValues({
    required this.url,
    required this.anonKey,
  });

  final String url;

  /// Chave pública (anon/publishable) do projeto Supabase.
  final String anonKey;

  /// Alias alinhado ao SDK Supabase v2.
  String get publishableKey => anonKey;
}
