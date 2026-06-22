import 'dart:async';

import 'auth_credentials.dart';
import 'auth_datasource.dart';

/// Autenticação mock para desenvolvimento sem Supabase configurado.
class MockAuthDatasource implements AuthDatasource {
  MockAuthDatasource();

  AuthCredentials? _current;
  final _controller = StreamController<AuthCredentials?>.broadcast();

  @override
  Stream<AuthCredentials?> get authStateChanges => _controller.stream;

  @override
  AuthCredentials? get currentCredentials => _current;

  @override
  Future<AuthCredentials> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (password.trim().isEmpty) {
      throw ArgumentError('Informe a senha.');
    }

    final normalizedEmail = email.trim().toLowerCase();
    final credentials = AuthCredentials(
      authUserId: 'mock-auth-${normalizedEmail.hashCode}',
      email: normalizedEmail,
      name: _nameFromEmail(normalizedEmail),
    );

    _current = credentials;
    _controller.add(credentials);
    return credentials;
  }

  @override
  Future<AuthCredentials> signUpWithPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    if (password.trim().length < 4) {
      throw ArgumentError('A senha deve ter ao menos 4 caracteres.');
    }

    final normalizedEmail = email.trim().toLowerCase();
    final credentials = AuthCredentials(
      authUserId: 'mock-auth-${normalizedEmail.hashCode}',
      email: normalizedEmail,
      name: name.trim(),
    );

    _current = credentials;
    _controller.add(credentials);
    return credentials;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first;
    return local
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map(
          (part) => part[0].toUpperCase() + part.substring(1),
        )
        .join(' ');
  }
}
