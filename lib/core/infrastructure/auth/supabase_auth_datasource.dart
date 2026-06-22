import '../../../infrastructure/supabase/supabase.dart';
import 'auth_credentials.dart';
import 'auth_datasource.dart';

/// Autenticação via [HardyOsSupabaseClient] — sem import direto do SDK.
class SupabaseAuthDatasource implements AuthDatasource {
  SupabaseAuthDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  @override
  Stream<AuthCredentials?> get authStateChanges {
    return _client.authStateChanges.map(_mapSession);
  }

  @override
  AuthCredentials? get currentCredentials {
    final session = _client.currentAuthSession;
    if (session == null) return null;
    return _mapSession(session);
  }

  @override
  Future<AuthCredentials> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final session = await _client.signInWithPassword(
      email: email,
      password: password,
    );
    return _mapSession(session)!;
  }

  @override
  Future<AuthCredentials> signUpWithPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final session = await _client.signUpWithPassword(
      name: name,
      email: email,
      password: password,
    );
    return _mapSession(session)!;
  }

  @override
  Future<void> signOut() => _client.signOut();

  AuthCredentials? _mapSession(HardyOsAuthSession? session) {
    if (session == null) return null;
    return AuthCredentials(
      authUserId: session.authUserId,
      email: session.email,
      name: session.name,
      accessToken: session.accessToken,
    );
  }
}
