/// Configuração do módulo opcional Passkeys (feature flag).
abstract final class PasskeysAuthConfig {
  /// Ativar via: `--dart-define=HARDYOS_PASSKEYS_ENABLED=true`
  static const bool isFeatureEnabled = bool.fromEnvironment(
    'HARDYOS_PASSKEYS_ENABLED',
    defaultValue: false,
  );
}
