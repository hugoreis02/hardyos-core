/// Contrato opcional de autenticação por Passkeys (plataforma Web).
///
/// Não faz parte do Core HardyOS. Supabase Auth permanece o sistema oficial.
abstract class PasskeysAuthAdapter {
  Future<void> initialize();

  Future<bool> isAvailable();

  Future<void> authenticate();
}
