import '../../../../infrastructure/supabase/supabase.dart';
import 'core_audit_log_entry.dart';
import 'hardyos_logger.dart';

/// Persistência de auditoria via Supabase.
class SupabaseAuditDatasource {
  SupabaseAuditDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _table = 'core_audit_logs';

  Future<void> insert(CoreAuditLogEntry entry) async {
    HardyOsLogger.info(
      'supabase.audit',
      'insert',
      {'table': _table, 'action': entry.actionType.value},
    );

    await _client.from(_table).insert(entry.toJson());
  }
}
