/// Simple example showing how to use flutter_vscode_logger
library;

import 'package:flutter/material.dart';
import 'package:flutter_vscode_logger/flutter_vscode_logger.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the logger
  VscodeLogger.instance.init(
    appName: 'My App',
    minLevel: LogLevel.debug,
    printToConsole: true,
  );

  // Basic logging
  logger.debug('Debug message');
  logger.info('Info message');
  logger.warning('Warning message');
  logger.error('Error message');
  logger.fatal('Fatal message');

  // Logging with tags
  logger.info('User logged in', tag: 'AUTH');

  // Logging with extra data
  logger.debug('API Response', tag: 'NETWORK', extra: {'statusCode': 200});

  // Error logging with stack trace
  try {
    throw Exception('Something went wrong');
  } catch (e, stackTrace) {
    logger.error('Caught exception', error: e, stackTrace: stackTrace);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Logger Demo')),
        body: Center(
          child: ElevatedButton(
            onPressed: () => logger.info('Button pressed!', tag: 'UI'),
            child: const Text('Log Message'),
          ),
        ),
      ),
    );
  }
}
