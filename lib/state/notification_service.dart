import 'dart:io';

import 'package:flutter/services.dart';

/// Lightweight native system notification dispatcher for Android, macOS, Linux,
/// and Windows. Keeps messages concise and never throws on headless/test runs.
class SystemNotificationService {
  static const MethodChannel _androidChannel =
      MethodChannel('com.omnifetch.app/engine');

  Future<void> notifyCompleted(String mediaTitle) {
    return show(
      title: '下載完成',
      body: _truncate(mediaTitle),
    );
  }

  Future<void> notifyFailed(String mediaTitle) {
    return show(
      title: '下載失敗',
      body: _truncate(mediaTitle),
    );
  }

  Future<void> show({required String title, required String body}) async {
    try {
      if (Platform.isAndroid) {
        await _androidChannel.invokeMethod<void>('showNotification', {
          'title': title,
          'body': body,
        });
      } else if (Platform.isMacOS) {
        final safeTitle = _escapeAppleScript(title);
        final safeBody = _escapeAppleScript(body);
        await Process.run('osascript', [
          '-e',
          'display notification "$safeBody" with title "$safeTitle"',
        ]);
      } else if (Platform.isLinux) {
        await Process.run('notify-send', [
          '-a',
          '萬象流影',
          title,
          body,
        ]);
      } else if (Platform.isWindows) {
        final safeTitle = _escapeXml(title);
        final safeBody = _escapeXml(body);
        final script = '''
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
\$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
\$xml.LoadXml("<toast><visual><binding template='ToastText02'><text id='1'>$safeTitle</text><text id='2'>$safeBody</text></binding></visual></toast>")
\$toast = New-Object Windows.UI.Notifications.ToastNotification \$xml
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("OmniFetch").Show(\$toast)
''';
        await Process.run('powershell', [
          '-NoProfile',
          '-WindowStyle',
          'Hidden',
          '-Command',
          script,
        ]);
      }
    } catch (_) {
      // Ignore notification errors in tests or restricted desktop sessions.
    }
  }

  static String _truncate(String text) {
    final trimmed = text.trim();
    if (trimmed.length <= 48) return trimmed;
    return '${trimmed.substring(0, 47)}…';
  }

  static String _escapeAppleScript(String input) =>
      input.replaceAll(r'\', r'\\').replaceAll('"', r'\"');

  static String _escapeXml(String input) => input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}
