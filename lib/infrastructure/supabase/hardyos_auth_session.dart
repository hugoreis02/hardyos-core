/// Sessão normalizada da camada Supabase Auth do HardyOS.
class HardyOsAuthSession {
  const HardyOsAuthSession({
    required this.authUserId,
    required this.email,
    this.name,
    this.accessToken,
  });

  final String authUserId;
  final String email;
  final String? name;
  final String? accessToken;
}
