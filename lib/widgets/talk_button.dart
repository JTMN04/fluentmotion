import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_text.dart';

class TalkButton extends StatefulWidget {
  const TalkButton({
    super.key,
    required this.listening,
    required this.onPressed,
  });

  final bool listening;
  final VoidCallback onPressed;

  @override
  State<TalkButton> createState() => _TalkButtonState();
}

class _TalkButtonState extends State<TalkButton> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final listening = widget.listening;

    return Semantics(
      button: true,
      label: listening ? 'Stop listening' : 'Start listening',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: _pressed ? 0.94 : 1,
              duration: AppMotion.fast,
              curve: AppMotion.curve,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: listening ? 1 : 0),
                duration: AppMotion.medium,
                curve: AppMotion.curve,
                builder: (context, t, _) => CustomPaint(
                  size: const Size.square(112),
                  painter: _RingPainter(t),
                ),
              ),
            ),
            const SizedBox(height: 18),
            AnimatedDefaultTextStyle(
              duration: AppMotion.fast,
              curve: AppMotion.curve,
              style: AppText.label.copyWith(
                color: listening ? AppColors.copper : AppColors.ink,
                fontWeight: listening ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(listening ? 'LISTENING' : 'TAP TO SPEAK'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t);

  /// 0 = idle, 1 = listening.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = lerpDouble(1.5, 3, t)!
      ..color = Color.lerp(AppColors.ink, AppColors.copper, t)!;
    canvas.drawCircle(center, size.shortestSide / 2 - 2, ring);

    final dot = Paint()..color = AppColors.copper;
    canvas.drawCircle(center, lerpDouble(8, 30, t)!, dot);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}
