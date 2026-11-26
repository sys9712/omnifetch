import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Listens for shared URLs sent to OmniFetch from other Android apps
/// via `ACTION_SEND` (`text/plain`).
class ShareIntentService {
  static const MethodChannel _channel = MethodChannel('com.omnifetch.app/share');
  static final RegExp _urlRegex = RegExp(r'https?://[^\s]+', caseSensitive: false);

  final StreamController<String> _urlController = StreamController<String>.broadcast();
  bool _initialized = false;

  Stream<String> get sharedUrls => _urlController.stream;

  Future<void> initialize() async {
    if (_initialized || !Platform.isAndroid) return;
    _initialized = true;

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedText') {
        final text = call.arguments?.toString() ?? '';
        final url = extractFirstUrl(text);
        if (url != null) {
          _urlController.add(url);
        }
      }
    });

    try {
      final initial = await _channel.invokeMethod<String>('getInitialSharedText');
      if (initial != null) {
        final url = extractFirstUrl(initial);
        if (url != null) {
          _urlController.add(url);
        }
      }
    } catch (_) {
      // Ignore on unsupported platforms or tests.
    }
  }

  static String? extractFirstUrl(String text) {
    final match = _urlRegex.firstMatch(text);
    return match?.group(0);
  }

  void dispose() {
    _urlController.close();
  }
}
