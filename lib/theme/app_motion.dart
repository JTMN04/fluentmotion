import 'package:flutter/animation.dart';

abstract final class AppMotion {
  static const curve = Cubic(0.2, 0.8, 0.2, 1);
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 420);
}
