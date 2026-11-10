import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class StageHeadline extends StatelessWidget {
  const StageHeadline({super.key});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppText.display.copyWith(fontSize: 30, letterSpacing: -0.8),
        children: [
          const TextSpan(text: 'Say it. Watch it\n'),
          TextSpan(
            text: 'signed.',
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: AppColors.copper,
            ),
          ),
        ],
      ),
    );
  }
}
