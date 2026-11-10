import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_text.dart';

class TranscriptView extends StatelessWidget {
  const TranscriptView({super.key, required this.words, required this.isFinal});

  final String words;
  final bool isFinal;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      reverse: true,
      child: AnimatedDefaultTextStyle(
        duration: AppMotion.medium,
        curve: AppMotion.curve,
        style: AppText.transcript.copyWith(
          fontSize: 26,
          color: isFinal ? AppColors.ink : AppColors.inkSoft,
        ),
        child: Text(words),
      ),
    );
  }
}
