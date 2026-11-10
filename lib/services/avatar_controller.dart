import 'dart:convert';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class AvatarController {
  InAppWebViewController? _web;

  /// Called when a sign started with [playSign] has finished.
  VoidCallback? onSignDone;

  void attach(InAppWebViewController web) => _web = web;

  Future<void> _run(String call) async {
    await _web?.evaluateJavascript(
      source: 'window.fluent && window.fluent.$call',
    );
  }

  Future<void> setBone(String bone, double x, double y, double z) =>
      _run('setBone("$bone", $x, $y, $z)');

  Future<void> resetPose() => _run('resetPose()');

  Future<void> setZoom(double value) => _run('setZoom($value)');

  Future<void> playSign(Map<String, dynamic> sign, {double speed = 1}) =>
      _run('playSign(${jsonEncode(sign)}, $speed)');
}
