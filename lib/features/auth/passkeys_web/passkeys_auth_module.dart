import 'no_passkeys_auth_adapter.dart';
import 'passkeys_auth_adapter.dart';
import 'passkeys_auth_adapter_factory.dart';
import 'passkeys_auth_config.dart';

/// Ponto de entrada do módulo Passkeys Web — **não** faz parte do Core.
abstract final class PasskeysAuthModule {
  static PasskeysAuthAdapter? _adapter;
  static bool _initializationAttempted = false;

  static PasskeysAuthAdapter get adapter {
    _adapter ??= resolveAdapter();
    return _adapter!;
  }

  static bool get isFeatureEnabled => PasskeysAuthConfig.isFeatureEnabled;

  /// Indica se a feature flag está ligada (não garante WebAuthn disponível).
  static bool get isActive => isFeatureEnabled;

  /// Inicialização lazy e segura — falhas são ignoradas silenciosamente.
  static Future<void> initializeIfEnabled() async {
    if (!isFeatureEnabled || _initializationAttempted) return;
    _initializationAttempted = true;

    try {
      await adapter.initialize();
    } catch (_) {
      _adapter = const NoPasskeysAuthAdapter();
    }
  }

  static PasskeysAuthAdapter resolveAdapter() {
    if (!isFeatureEnabled) {
      return const NoPasskeysAuthAdapter();
    }
    return createPasskeysAuthAdapter();
  }
}
