/// Módulo opcional de autenticação Passkeys (Web) — fora do Core HardyOS.
///
/// Uso futuro (feature flag):
/// ```dart
/// await PasskeysAuthModule.initializeIfEnabled();
/// if (await PasskeysAuthModule.adapter.isAvailable()) {
///   await PasskeysAuthModule.adapter.authenticate();
/// }
/// ```
///
/// **Proibido** importar este barrel em `main.dart` ou bootstrap global.
library;

export 'passkeys_auth_adapter.dart';
export 'passkeys_auth_config.dart';
export 'passkeys_auth_module.dart';
export 'no_passkeys_auth_adapter.dart';
