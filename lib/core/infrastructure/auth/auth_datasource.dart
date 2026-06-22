import 'auth_credentials.dart';

/// Contrato de autenticação — Supabase Auth ou mock de desenvolvimento.
abstract class AuthDatasource {
  Stream<AuthCredentials?> get authStateChanges;

  AuthCredentials? get currentCredentials;

  Future<AuthCredentials> signInWithPassword({
    required String email,
    required String password,
  });

  Future<AuthCredentials> signUpWithPassword({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
