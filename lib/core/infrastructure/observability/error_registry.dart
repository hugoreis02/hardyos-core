/// Entrada agregada de erro não fatal.
class ErrorRegistryEntry {
  ErrorRegistryEntry({
    required this.type,
    required this.origin,
    required this.message,
    required this.firstSeenAt,
    required this.lastSeenAt,
    required this.count,
  });

  final String type;
  final String origin;
  final String message;
  final DateTime firstSeenAt;
  final DateTime lastSeenAt;
  final int count;
}

/// Registro em memória de erros não fatais agrupados por tipo e origem.
class ErrorRegistry {
  final Map<String, ErrorRegistryEntry> _entries = {};

  List<ErrorRegistryEntry> get entries {
    final list = _entries.values.toList()
      ..sort((a, b) => b.lastSeenAt.compareTo(a.lastSeenAt));
    return List.unmodifiable(list);
  }

  int get totalRecorded =>
      _entries.values.fold<int>(0, (sum, entry) => sum + entry.count);

  int get uniqueErrorCount => _entries.length;

  void record({
    required String type,
    required String origin,
    required String message,
  }) {
    final key = '$type::$origin::$message';
    final now = DateTime.now().toUtc();
    final existing = _entries[key];

    if (existing == null) {
      _entries[key] = ErrorRegistryEntry(
        type: type,
        origin: origin,
        message: message,
        firstSeenAt: now,
        lastSeenAt: now,
        count: 1,
      );
      return;
    }

    _entries[key] = ErrorRegistryEntry(
      type: existing.type,
      origin: existing.origin,
      message: existing.message,
      firstSeenAt: existing.firstSeenAt,
      lastSeenAt: now,
      count: existing.count + 1,
    );
  }

  List<ErrorRegistryEntry> topByFrequency({int limit = 10}) {
    final sorted = entries.toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    if (sorted.length <= limit) return List.unmodifiable(sorted);
    return List.unmodifiable(sorted.sublist(0, limit));
  }

  void clear() => _entries.clear();
}
