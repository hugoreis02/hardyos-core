import '../../../../application/auth/auth_service.dart';
import '../../../../application/auth/models/auth_session.dart';
import '../../../../infrastructure/auth/auth_datasource.dart';
import '../health_check.dart';
import '../health_check_result.dart';

/// Verifica se existe sessão de autenticação válida.
class AuthSessionHealthCheck implements HealthCheck {
  AuthSessionHealthCheck({required AuthService authService})
      : _authService = authService;

  final AuthService _authService;

  @override
  String get name => 'auth.session_valid';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    final session = await _authService.getCurrentSession();
    stopwatch.stop();

    if (!session.isAuthenticated) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Nenhuma sessão autenticada ativa.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (session.accessToken == null || session.accessToken!.isEmpty) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Sessão autenticada sem token de acesso.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    return HealthCheckResult(
      name: name,
      status: HealthCheckStatus.healthy,
      message: 'Sessão autenticada válida (${session.status.name}).',
      timestamp: startedAt.toUtc(),
      duration: stopwatch.elapsed,
    );
  }
}

/// Verifica se a conexão Auth está operacional.
class AuthConnectionHealthCheck implements HealthCheck {
  AuthConnectionHealthCheck({required AuthDatasource authDatasource})
      : _authDatasource = authDatasource;

  final AuthDatasource _authDatasource;

  @override
  String get name => 'auth.connection_active';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    try {
      final stream = _authDatasource.authStateChanges;
      final credentials = _authDatasource.currentCredentials;
      stopwatch.stop();

      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.healthy,
        message: credentials == null
            ? 'Conexão Auth ativa (stream ${stream.runtimeType}).'
            : 'Conexão Auth ativa com credenciais presentes.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    } catch (error) {
      stopwatch.stop();
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Falha ao verificar conexão Auth: $error',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }
  }
}

/// Verifica memberships quando o usuário está autenticado.
class AuthMembershipHealthCheck implements HealthCheck {
  AuthMembershipHealthCheck({required AuthService authService})
      : _authService = authService;

  final AuthService _authService;

  @override
  String get name => 'auth.membership_valid';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    final session = await _authService.getCurrentSession();
    stopwatch.stop();

    if (!session.isAuthenticated) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Membership ignorado — usuário não autenticado.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (session.status == AuthSessionStatus.noOrganizationAccess) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Usuário autenticado sem memberships organizacionais.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (session.memberships.isEmpty) {
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Sessão autenticada sem memberships registrados.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    return HealthCheckResult(
      name: name,
      status: HealthCheckStatus.healthy,
      message:
          '${session.memberships.length} membership(s) válido(s) na sessão.',
      timestamp: startedAt.toUtc(),
      duration: stopwatch.elapsed,
    );
  }
}
