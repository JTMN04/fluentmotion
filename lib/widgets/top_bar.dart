import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    this.title = 'FLUENTMOTION',
    required this.trailing,
  });

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppText.label),
            trailing,
          ],
        ),
        const Divider(height: 1, thickness: 1, color: AppColors.rule),
      ],
    );
  }
}
