import 'dart:developer' as developer;

import 'package:supabase_flutter/supabase_flutter.dart';

import 'hardyos_auth_session.dart';
import 'supabase_config.dart';
import 'supabase_exception.dart';

/// Cliente Supabase oficial e singleton do ecossistema HardyOS.
///
/// Única porta de entrada para o SDK Supabase na aplicação.
/// Módulos Core, Apps e Analytics devem depender desta classe —
/// nunca importar `supabase_flutter` diretamente.
///
/// Preparado para Fase 6.2:
/// - [auth] — Supabase Auth
/// - [from] — PostgreSQL / PostgREST
/// - [storage] — Supabase Storage
/// - RLS — aplicado no backend; client opera com anon key
class HardyOsSupabaseClient {
  HardyOsSupabaseClient._();

  static final HardyOsSupabaseClient instance = HardyOsSupabaseClient._();

  bool _initialized = false;

  /// Indica se o client já foi inicializado nesta sessão.
  bool get isInitialized => _initialized;

  /// Inicializa o Supabase uma única vez por processo.
  ///
  /// Idempotente: chamadas subsequentes retornam imediatamente.
  Future<void> initialize({SupabaseConfigValues? config}) async {
    if (_initialized) return;

    final resolved = config ?? SupabaseConfig.fromEnvironment();

    await Supabase.initialize(
      url: resolved.url,
      publishableKey: resolved.publishableKey,
    );

    _initialized = true;
  }

  /// Cliente Supabase subjacente.
  SupabaseClient get client {
    if (!_initialized) {
      throw HardyOsSupabaseException.notInitialized();
    }
    return Supabase.instance.client;
  }

  // ── Pontos de extensão Fase 6.2 ───────────────────────────────────────────

  /// Acesso preparado a Supabase Auth.
  GoTrueClient get auth => client.auth;

  /// Acesso preparado ao PostgreSQL via PostgREST.
  SupabaseQueryBuilder from(String table) {
    developer.log('query: $table', name: 'HardyOS.supabase');
    return client.from(table);
  }

  /// Chamadas RPC ao PostgreSQL (agregações, funções SQL).
  Future<dynamic> rpc(
    String fn, {
    Map<String, dynamic>? params,
  }) async {
    developer.log('rpc: $fn', name: 'HardyOS.supabase');
    return client.rpc(fn, params: params);
  }

  /// Contagem exata de linhas em uma tabela PostgREST com filtros opcionais.
  Future<int> countRows(
    String table, {
    String columnEq = 'organization_id',
    String? valueEq,
  }) async {
    developer.log('count: $table', name: 'HardyOS.supabase');
    var query = client.from(table).select('id');
    if (valueEq != null) {
      query = query.eq(columnEq, valueEq);
    }
    final response = await query.count(CountOption.exact);
    return response.count;
  }

  /// Acesso preparado a Supabase Storage.
  SupabaseStorageClient get storage => client.storage;

  // ── Supabase Auth (Fase 6.3) ──────────────────────────────────────────────

  Stream<HardyOsAuthSession?> get authStateChanges {
    return auth.onAuthStateChange.map((event) {
      final session = event.session;
      if (session == null) return null;
      return _mapAuthSession(session);
    });
  }

  HardyOsAuthSession? get currentAuthSession {
    final session = auth.currentSession;
    if (session == null) return null;
    return _mapAuthSession(session);
  }

  Future<HardyOsAuthSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final response = await auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    final session = response.session;
    if (session == null) {
      throw HardyOsSupabaseException('Sessão não retornada após login.');
    }

    return _mapAuthSession(session);
  }

  Future<HardyOsAuthSession> signUpWithPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await auth.signUp(
      email: email.trim(),
      password: password,
      data: {'name': name.trim()},
    );

    final session = response.session;
    if (session == null) {
      throw HardyOsSupabaseException(
        'Conta criada. Confirme o e-mail antes de entrar.',
      );
    }

    return _mapAuthSession(session);
  }

  Future<void> signOut() => auth.signOut();

  HardyOsAuthSession _mapAuthSession(Session session) {
    final metadata = session.user.userMetadata;
    final name = metadata?['name'] as String?;

    return HardyOsAuthSession(
      authUserId: session.user.id,
      email: session.user.email ?? '',
      name: name,
      accessToken: session.accessToken,
    );
  }
}
