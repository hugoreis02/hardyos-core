import '../../../../core/infrastructure/observability/hardyos_logger.dart';
import 'passkeys_auth_adapter.dart';

/// Implementação Web stub — sem import de `passkeys` / WebAuthn no Core.
///
/// Quando o módulo for ativado via feature flag, substituir por integração
/// real dentro deste arquivo (ou adapter dedicado), sem tocar no bootstrap.
class WebPasskeysAuthAdapter implements PasskeysAuthAdapter {
  WebPasskeysAuthAdapter();

  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    HardyOsLogger.info(
      'passkeys.web',
      'Módulo Web preparado (stub — sem bundle.js global)',
    );

    _initialized = true;
  }

  @override
  Future<bool> isAvailable() async {
    // Stub: retorna false até integração WebAuthn explícita ser plugada aqui.
    return false;
  }

  @override
  Future<void> authenticate() async {
    throw UnsupportedError(
      'Passkeys Web não está ativado. Use Supabase Auth (email/senha).',
    );
  }
}

/// Factory usada apenas quando [PasskeysAuthConfig.isFeatureEnabled] é true.
PasskeysAuthAdapter createWebPasskeysAuthAdapter() {
  return WebPasskeysAuthAdapter();
}
