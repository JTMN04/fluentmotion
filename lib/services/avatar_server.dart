import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

abstract final class AvatarServer {
  static const String origin = 'http://localhost:8080';
  static final InAppLocalhostServer _server = InAppLocalhostServer(
    documentRoot: 'assets',
  );
  static bool _started = false;

  static Future<void> start() async {
    if (_started) return;
    try {
      await _server.start();
      _started = true;
    } catch (error) {
      debugPrint('Avatar server failed to start: $error');
    }
  }
}
