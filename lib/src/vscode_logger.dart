import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import 'log_entry.dart';
import 'log_level.dart';

/// Special tag used by VS Code extension to identify logs
const String _logTag = '📋VSCODE_LOG📋';

/// Main logger class that sends logs to VS Code extension via debug console
class VscodeLogger {
  static VscodeLogger? _instance;
  static VscodeLogger get instance => _instance ??= VscodeLogger._();

  VscodeLogger._();

  factory VscodeLogger() => instance;

  final List<LogEntry> _logHistory = [];
  int _maxHistorySize = 1000;

  String _appName = 'Flutter App';
  LogLevel _minLevel = LogLevel.debug;
  bool _printToConsole = true;
  bool _useDevLog = true;

  final _logStreamController = StreamController<LogEntry>.broadcast();
  Stream<LogEntry> get logStream => _logStreamController.stream;

  /// Initialize the logger
  void init({
    String? appName,
    LogLevel minLevel = LogLevel.debug,
    bool printToConsole = true,
    bool useDevLog = true,
    int maxHistorySize = 1000,
  }) {
    _appName = appName ?? 'Flutter App';
    _minLevel = minLevel;
    _printToConsole = printToConsole;
    _useDevLog = useDevLog;
    _maxHistorySize = maxHistorySize;

    _sendAppInfo();
  }

  void _sendAppInfo() {
    _output({
      'type': 'appInfo',
      'appName': _appName,
      'platform': _getPlatform(),
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  String _getPlatform() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.linux:
        return 'linux';
      case TargetPlatform.fuchsia:
        return 'fuchsia';
    }
  }

  void _output(Map<String, dynamic> data) {
    final json = jsonEncode(data);
    final output = '$_logTag$json';

    // Send to extension via developer.log (this goes to debug console for extension to intercept)
    // We use developer.log because it's the standard way to send structured data
    // that VS Code extension can intercept from the debug adapter
    if (_useDevLog) {
      developer.log(output, name: 'vscode_logger');
    } else {
      // For web or when developer.log is not available
      // ignore: avoid_print
      print(output);
    }
  }

  void _sendLog(LogEntry entry) {
    _output({
      'type': 'log',
      'appName': _appName,
      ...entry.toJson(),
    });
  }

  /// Log a message
  void log(
    String message, {
    LogLevel level = LogLevel.info,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? extra,
  }) {
    if (level.priority < _minLevel.priority) return;

    final entry = LogEntry(
      message: message,
      level: level,
      tag: tag,
      stackTrace: error != null ? '$error\n${stackTrace ?? StackTrace.current}' : stackTrace?.toString(),
      extra: extra,
    );

    // Add to history
    _logHistory.add(entry);
    if (_logHistory.length > _maxHistorySize) {
      _logHistory.removeAt(0);
    }

    // Notify local listeners
    _logStreamController.add(entry);

    // Print human-readable to console if enabled
    if (_printToConsole) {
      debugPrint(entry.toString());
    }

    // Send structured log for VS Code extension
    _sendLog(entry);
  }

  /// Log debug message
  void debug(String message, {String? tag, Map<String, dynamic>? extra}) {
    log(message, level: LogLevel.debug, tag: tag, extra: extra);
  }

  /// Log info message
  void info(String message, {String? tag, Map<String, dynamic>? extra}) {
    log(message, level: LogLevel.info, tag: tag, extra: extra);
  }

  /// Log warning message
  void warning(String message, {String? tag, Map<String, dynamic>? extra}) {
    log(message, level: LogLevel.warning, tag: tag, extra: extra);
  }

  /// Log error message
  void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? extra,
  }) {
    log(
      message,
      level: LogLevel.error,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
      extra: extra,
    );
  }

  /// Log fatal message
  void fatal(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? extra,
  }) {
    log(
      message,
      level: LogLevel.fatal,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
      extra: extra,
    );
  }

  /// Clear log history
  void clearHistory() {
    _logHistory.clear();
    _output({'type': 'clear'});
  }

  /// Dispose the logger
  Future<void> dispose() async {
    await _logStreamController.close();
    _instance = null;
  }

  /// Get log history
  List<LogEntry> get history => List.unmodifiable(_logHistory);
}

/// Global logger instance for convenience
VscodeLogger get logger => VscodeLogger.instance;
