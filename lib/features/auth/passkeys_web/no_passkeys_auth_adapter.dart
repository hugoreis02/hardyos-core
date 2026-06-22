import '../../../../core/infrastructure/observability/hardyos_logger.dart';
import 'passkeys_auth_adapter.dart';

/// Fallback seguro — Passkeys desativado; nunca impede o bootstrap.
class NoPasskeysAuthAdapter implements PasskeysAuthAdapter {
  const NoPasskeysAuthAdapter();

  @override
  Future<void> initialize() async {
    HardyOsLogger.info(
      'passkeys.module',
      'Passkeys inativo — usando Supabase Auth padrão',
    );
  }

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<void> authenticate() async {
    HardyOsLogger.warn(
      'passkeys.module',
      'authenticate ignorado — módulo Passkeys inativo',
    );
  }
}
