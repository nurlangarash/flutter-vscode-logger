/// Log severity levels
enum LogLevel {
  debug('DEBUG', 0),
  info('INFO', 1),
  warning('WARNING', 2),
  error('ERROR', 3),
  fatal('FATAL', 4);

  const LogLevel(this.name, this.priority);

  final String name;
  final int priority;

  String get emoji {
    switch (this) {
      case LogLevel.debug:
        return '🔍';
      case LogLevel.info:
        return 'ℹ️';
      case LogLevel.warning:
        return '⚠️';
      case LogLevel.error:
        return '❌';
      case LogLevel.fatal:
        return '💀';
    }
  }

  String get color {
    switch (this) {
      case LogLevel.debug:
        return '#808080'; // gray
      case LogLevel.info:
        return '#2196F3'; // blue
      case LogLevel.warning:
        return '#FF9800'; // orange
      case LogLevel.error:
        return '#F44336'; // red
      case LogLevel.fatal:
        return '#9C27B0'; // purple
    }
  }
}
