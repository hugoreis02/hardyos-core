import 'core_audit_context.dart';
import 'core_audit_log_entry.dart';
import 'hardyos_logger.dart';
import 'in_memory_audit_datasource.dart';
import 'supabase_audit_datasource.dart';

/// Serviço de auditoria leve do Core (infraestrutura).
abstract final class CoreAuditService {
  static InMemoryAuditDatasource? _memoryDatasource;
  static SupabaseAuditDatasource? _supabaseDatasource;
  static bool _useSupabase = false;

  static void initialize({required bool useSupabase}) {
    _useSupabase = useSupabase;
    _memoryDatasource = InMemoryAuditDatasource();
    if (useSupabase) {
      _supabaseDatasource = SupabaseAuditDatasource();
    }
  }

  static Future<void> record(CoreAuditLogEntry entry) async {
    final resolved = withActor(entry);

    HardyOsLogger.info(
      'audit.core',
      resolved.actionType.value,
      {
        'entityType': resolved.entityType.value,
        'entityId': resolved.entityId,
        'organizationId': resolved.organizationId,
        'actorUserId': resolved.actorUserId,
      },
    );

    try {
      if (_useSupabase && _supabaseDatasource != null) {
        await _supabaseDatasource!.insert(resolved);
      } else {
        await _memoryDatasource?.insert(resolved);
      }
    } catch (error, stackTrace) {
      HardyOsLogger.error(
        'audit.core',
        'Falha ao persistir auditoria',
        {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
    }
  }
}
