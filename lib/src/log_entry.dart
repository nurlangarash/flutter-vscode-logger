import 'dart:convert';

import 'log_level.dart';

/// Represents a single log entry
class LogEntry {
  final String message;
  final LogLevel level;
  final DateTime timestamp;
  final String? tag;
  final String? stackTrace;
  final Map<String, dynamic>? extra;

  LogEntry({required this.message, required this.level, DateTime? timestamp, this.tag, this.stackTrace, this.extra})
    : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'level': level.name,
      'levelPriority': level.priority,
      'color': level.color,
      'emoji': level.emoji,
      'timestamp': timestamp.toIso8601String(),
      'tag': tag,
      'stackTrace': stackTrace,
      'extra': extra,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      message: json['message'] as String,
      level: LogLevel.values.firstWhere((l) => l.name == json['level'], orElse: () => LogLevel.info),
      timestamp: DateTime.parse(json['timestamp'] as String),
      tag: json['tag'] as String?,
      stackTrace: json['stackTrace'] as String?,
      extra: json['extra'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.write('[${level.emoji} ${level.name}]');
    if (tag != null) {
      buffer.write(' [$tag]');
    }
    buffer.write(' $message');
    if (stackTrace != null) {
      buffer.write('\n$stackTrace');
    }
    return buffer.toString();
  }
}
