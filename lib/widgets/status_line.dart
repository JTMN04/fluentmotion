import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_text.dart';

class StatusLine extends StatelessWidget {
  const StatusLine({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: AnimatedOpacity(
        opacity: message == null ? 0 : 1,
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        child: Text(
          message ?? '',
          textAlign: TextAlign.center,
          style: AppText.label.copyWith(
            color: AppColors.copper,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
