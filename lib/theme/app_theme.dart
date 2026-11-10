import 'package:flutter/material.dart';
import 'app_colors.dart';

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: const ColorScheme.light(
      primary: AppColors.copper,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
    ),
    splashFactory: NoSplash.splashFactory,
  );
}
