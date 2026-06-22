import 'observability_event.dart';

/// Timeline em memória dos eventos recentes do ecossistema.
class ObservabilityTimeline {
  ObservabilityTimeline({this.maxEvents = 500});

  final int maxEvents;

  final List<ObservabilityEvent> _events = [];

  List<ObservabilityEvent> get events => List.unmodifiable(_events);

  int get length => _events.length;

  void record(ObservabilityEvent event) {
    _events.add(event);
    if (_events.length > maxEvents) {
      _events.removeRange(0, _events.length - maxEvents);
    }
  }

  List<ObservabilityEvent> recent({int limit = 50}) {
    if (limit <= 0) return const [];
    if (_events.length <= limit) return List.unmodifiable(_events);
    return List.unmodifiable(_events.sublist(_events.length - limit));
  }

  List<ObservabilityEvent> byType(ObservabilityEventType type) {
    return List.unmodifiable(
      _events.where((event) => event.type == type),
    );
  }

  void clear() => _events.clear();
}
