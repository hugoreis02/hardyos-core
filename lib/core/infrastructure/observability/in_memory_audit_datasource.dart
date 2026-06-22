import 'core_audit_log_entry.dart';

/// Persistência de auditoria em memória (dev / mock).
class InMemoryAuditDatasource {
  final List<CoreAuditLogEntry> _entries = [];

  List<CoreAuditLogEntry> get entries => List.unmodifiable(_entries);

  Future<void> insert(CoreAuditLogEntry entry) async {
    _entries.add(entry);
  }
}
