import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract final class AppText {
  static TextStyle display = GoogleFonts.fraunces(
    fontSize: 48,
    fontWeight: FontWeight.w300,
    height: 1.04,
    letterSpacing: -1.4,
    color: AppColors.ink,
  );

  static TextStyle label = GoogleFonts.instrumentSans(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 2.4,
    color: AppColors.ink,
  );

  static TextStyle transcript = GoogleFonts.fraunces(
    fontSize: 34,
    fontWeight: FontWeight.w300,
    height: 1.15,
    letterSpacing: -0.6,
    color: AppColors.ink,
  );
}
