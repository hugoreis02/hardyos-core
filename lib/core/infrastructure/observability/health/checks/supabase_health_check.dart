import '../../../../../infrastructure/supabase/hardyos_supabase_client.dart';
import '../../../../../infrastructure/supabase/supabase_config.dart';
import '../health_check.dart';
import '../health_check_result.dart';

/// Verifica inicialização e comunicação do cliente Supabase.
class SupabaseClientHealthCheck implements HealthCheck {
  SupabaseClientHealthCheck({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  @override
  String get name => 'supabase.client_initialized';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    if (!SupabaseConfig.isConfigured) {
      stopwatch.stop();
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Supabase não configurado — operação em modo mock.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (!_client.isInitialized) {
      stopwatch.stop();
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Supabase configurado, mas cliente não inicializado.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    stopwatch.stop();
    return HealthCheckResult(
      name: name,
      status: HealthCheckStatus.healthy,
      message: 'Cliente Supabase inicializado.',
      timestamp: startedAt.toUtc(),
      duration: stopwatch.elapsed,
    );
  }
}

/// Verifica disponibilidade de comunicação Auth via Supabase.
class SupabaseCommunicationHealthCheck implements HealthCheck {
  SupabaseCommunicationHealthCheck({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  @override
  String get name => 'supabase.communication_available';

  @override
  Future<HealthCheckResult> run() async {
    final startedAt = DateTime.now();
    final stopwatch = Stopwatch()..start();

    if (!SupabaseConfig.isConfigured) {
      stopwatch.stop();
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.warning,
        message: 'Comunicação Supabase indisponível — modo mock ativo.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    if (!_client.isInitialized) {
      stopwatch.stop();
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Cliente Supabase não inicializado para comunicação.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }

    try {
      final session = _client.currentAuthSession;
      stopwatch.stop();

      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.healthy,
        message: session == null
            ? 'Canal Auth Supabase acessível (sem sessão ativa).'
            : 'Canal Auth Supabase acessível com sessão ativa.',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    } catch (error) {
      stopwatch.stop();
      return HealthCheckResult(
        name: name,
        status: HealthCheckStatus.critical,
        message: 'Falha ao acessar canal Auth Supabase: $error',
        timestamp: startedAt.toUtc(),
        duration: stopwatch.elapsed,
      );
    }
  }
}
