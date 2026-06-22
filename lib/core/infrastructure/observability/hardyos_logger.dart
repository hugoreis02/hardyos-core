import 'dart:convert';
import 'dart:developer' as developer;

/// Logging estruturado — camada de infraestrutura apenas.
abstract final class HardyOsLogger {
  static const String _prefix = 'HardyOS';

  static bool enabled = true;

  static void info(
    String channel,
    String message, [
    Map<String, dynamic>? data,
  ]) {
    _log('INFO', channel, message, data);
  }

  static void warn(
    String channel,
    String message, [
    Map<String, dynamic>? data,
  ]) {
    _log('WARN', channel, message, data);
  }

  static void error(
    String channel,
    String message, [
    Map<String, dynamic>? data,
  ]) {
    _log('ERROR', channel, message, data);
  }

  static void _log(
    String level,
    String channel,
    String message,
    Map<String, dynamic>? data,
  ) {
    if (!enabled) return;

    final payload = {
      'level': level,
      'channel': channel,
      'message': message,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      if (data != null && data.isNotEmpty) 'data': data,
    };

    developer.log(
      jsonEncode(payload),
      name: '$_prefix.$channel',
      level: level == 'ERROR' ? 1000 : (level == 'WARN' ? 900 : 800),
    );
  }
}
