import 'dart:async';
import 'dart:collection';
import '../models/sign.dart';
import 'avatar_controller.dart';
import 'sign_library.dart';

class SignPlayer {
  SignPlayer({required this.avatar, required this.library}) {
    avatar.onSignDone = _next;
  }

  final AvatarController avatar;
  final SignLibrary library;
  final Queue<Sign> _queue = Queue<Sign>();
  Timer? _watchdog;
  bool _busy = false;

  void playText(String text) {
    _queue
      ..clear()
      ..addAll(library.signsFor(text));
    if (!_busy) _next();
  }

  void _next() {
    _watchdog?.cancel();
    if (_queue.isEmpty) {
      _busy = false;
      return;
    }
    _busy = true;
    final sign = _queue.removeFirst();
    avatar.playSign(sign.toPlayable());
    _watchdog = Timer(Duration(milliseconds: sign.durationMs + 1500), _next);
  }

  void dispose() => _watchdog?.cancel();
}
