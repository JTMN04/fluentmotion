import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_text.dart';

class PressableLabel extends StatefulWidget {
  const PressableLabel({
    super.key,
    required this.text,
    required this.onTap,
    this.selected = false,
  });

  final String text;
  final VoidCallback onTap;
  final bool selected;

  @override
  State<PressableLabel> createState() => _PressableLabelState();
}

class _PressableLabelState extends State<PressableLabel> {
  bool _down = false;

  void _setDown(bool value) => setState(() => _down = value);

  @override
  Widget build(BuildContext context) {
    final active = _down || widget.selected;
    return Semantics(
      button: true,
      label: widget.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setDown(true),
        onTapUp: (_) => _setDown(false),
        onTapCancel: () => _setDown(false),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.fast,
            curve: AppMotion.curve,
            style: AppText.label.copyWith(
              color: active ? AppColors.copper : AppColors.ink,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
            child: Text(widget.text),
          ),
        ),
      ),
    );
  }
}
