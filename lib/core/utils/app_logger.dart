import 'package:flutter/foundation.dart';

/// Privacy-focused structured logging utility.
/// STRICT RULE: Never logs message content, tokens, or personal identifiers.
class AppLogger {
  AppLogger._();

  static bool _debugEnabled = kDebugMode;

  static void configure({required bool enableDebug}) {
    _debugEnabled = kDebugMode && enableDebug;
  }

  static void info(String message, [String? tag]) {
    if (!_debugEnabled) return;
    final prefix = tag != null ? '[$tag] ' : '';
    debugPrint('[INFO] $prefix$message');
  }

  static void warn(String message, [String? tag]) {
    final prefix = tag != null ? '[$tag] ' : '';
    debugPrint('[WARN] $prefix$message');
  }

  static void error(
    String message, [
    dynamic error,
    StackTrace? stackTrace,
    String? tag,
  ]) {
    final prefix = tag != null ? '[$tag] ' : '';
    debugPrint('[ERROR] $prefix$message');
    if (error != null) {
      debugPrint('  Cause type: ${error.runtimeType}');
    }
    if (stackTrace != null && _debugEnabled) {
      debugPrint('  StackTrace: $stackTrace');
    }
  }
}
