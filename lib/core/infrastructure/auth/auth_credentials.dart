/// Credenciais normalizadas da camada de autenticação HardyOS.
class AuthCredentials {
  const AuthCredentials({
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
