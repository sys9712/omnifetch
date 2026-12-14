import 'dart:collection';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Lightweight diagnostic logger for OmniFetch Debug Mode.
///
/// Writes timestamped diagnostic entries to an in-memory ring buffer and,
/// when [enabled] is true, appends them to `<appSupportDir>/logs/omnifetch_debug.log`.
class DebugLogService {
  DebugLogService._();

  static final DebugLogService instance = DebugLogService._();

  static const int _maxMemoryLines = 600;
  static const int _maxFileBytes = 2 * 1024 * 1024; // 2 MB

  final ListQueue<String> _memoryLines = ListQueue<String>();
  bool _enabled = false;
  String? _cachedLogPath;
  Future<void> _writeChain = Future<void>.value();

  bool get enabled => _enabled;

  void setEnabled(bool value) {
    final changed = _enabled != value;
    _enabled = value;
    if (changed && value) {
      log(
        'DEBUG',
        'Debug mode enabled (os=${Platform.operatingSystem}, '
        'osVersion=${Platform.operatingSystemVersion})',
      );
    }
  }

  /// Appends a timestamped log line when debug mode is enabled.
  void log(String tag, String message) {
    if (!_enabled) return;
    _appendLine(tag, message);
  }

  /// Appends a diagnostic line into the in-memory ring buffer even if debug
  /// mode is off, and persists to disk when debug mode is enabled.
  void logDiagnostic(String tag, String message) {
    final line = _formatLine(tag, message);
    _pushMemory(line);
    if (_enabled) {
      _enqueueFileWrite(line);
    }
  }

  void _appendLine(String tag, String message) {
    final line = _formatLine(tag, message);
    _pushMemory(line);
    _enqueueFileWrite(line);
  }

  void _pushMemory(String line) {
    if (_memoryLines.length >= _maxMemoryLines) {
      _memoryLines.removeFirst();
    }
    _memoryLines.addLast(line);
  }

  String _formatLine(String tag, String message) {
    final now = DateTime.now();
    String pad2(int n) => n.toString().padLeft(2, '0');
    String pad3(int n) => n.toString().padLeft(3, '0');
    final ts =
        '${now.year}-${pad2(now.month)}-${pad2(now.day)} '
        '${pad2(now.hour)}:${pad2(now.minute)}:${pad2(now.second)}.${pad3(now.millisecond)}';
    final cleanMsg = message.replaceAll('\r\n', '\n').trimRight();
    return '[$ts] [$tag] $cleanMsg';
  }

  void _enqueueFileWrite(String line) {
    _writeChain = _writeChain.then((_) async {
      try {
        final file = File(await getLogFilePath());
        if (!await file.parent.exists()) {
          await file.parent.create(recursive: true);
        }
        if (await file.exists()) {
          final len = await file.length();
          if (len > _maxFileBytes) {
            final existing = await file.readAsString();
            final keepFrom = existing.length > 512 * 1024
                ? existing.length - 512 * 1024
                : 0;
            await file.writeAsString(
              '--- Log truncated ---\n${existing.substring(keepFrom)}',
              flush: true,
            );
          }
        }
        await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
      } catch (_) {
        // Ignore filesystem errors during logging.
      }
    });
  }

  /// Resolves the persistent log file path (`<appSupportDir>/logs/omnifetch_debug.log`).
  Future<String> getLogFilePath() async {
    if (_cachedLogPath != null) return _cachedLogPath!;
    try {
      final supportDir = await getApplicationSupportDirectory();
      _cachedLogPath = p.join(supportDir.path, 'logs', 'omnifetch_debug.log');
    } catch (_) {
      _cachedLogPath = p.join(
        Directory.systemTemp.path,
        'omnifetch_debug.log',
      );
    }
    return _cachedLogPath!;
  }

  /// Reads the latest log content (from disk if available, otherwise memory).
  Future<String> readRecentLogs({int maxChars = 40000}) async {
    await _writeChain;
    try {
      final file = File(await getLogFilePath());
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.trim().isNotEmpty) {
          if (content.length <= maxChars) return content;
          return '... (truncated) ...\n${content.substring(content.length - maxChars)}';
        }
      }
    } catch (_) {}
    return _memoryLines.join('\n');
  }

  /// Clears both the in-memory ring buffer and the on-disk log file.
  Future<void> clearLogs() async {
    _memoryLines.clear();
    await _writeChain;
    try {
      final file = File(await getLogFilePath());
      if (await file.exists()) {
        await file.writeAsString('', flush: true);
      }
    } catch (_) {}
  }

  /// Exports a copy of the debug log into [targetDir] with a timestamped name.
  Future<String?> exportLogToDirectory(String targetDir) async {
    if (targetDir.trim().isEmpty) return null;
    final content = await readRecentLogs(maxChars: 200000);
    if (content.trim().isEmpty) return null;
    final now = DateTime.now();
    String pad2(int n) => n.toString().padLeft(2, '0');
    final stamp =
        '${now.year}${pad2(now.month)}${pad2(now.day)}_${pad2(now.hour)}${pad2(now.minute)}${pad2(now.second)}';
    final dir = Directory(targetDir);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final outPath = p.join(dir.path, 'omnifetch_debug_$stamp.log');
    await File(outPath).writeAsString(content, flush: true);
    return outPath;
  }
}
