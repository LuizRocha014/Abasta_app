import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Plus Jakarta Sans type scale (rem base 16px) from the design system.
///
/// Financial numbers should use [tabular] for column alignment.
abstract final class AppType {
  static TextStyle _base(double size, double height, FontWeight weight,
      {double letterSpacing = 0, Color color = AppColors.fg1}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle get display =>
      _base(48, 56, FontWeight.w800, letterSpacing: -0.96);
  static TextStyle get h1 =>
      _base(32, 40, FontWeight.w700, letterSpacing: -0.32);
  static TextStyle get h2 => _base(24, 32, FontWeight.w700);
  static TextStyle get h3 => _base(18, 28, FontWeight.w600);
  static TextStyle get body => _base(16, 24, FontWeight.w400);
  static TextStyle get bodyStrong => _base(16, 24, FontWeight.w600);
  static TextStyle get small =>
      _base(14, 20, FontWeight.w500, color: AppColors.fg2);
  static TextStyle get caption =>
      _base(12, 16, FontWeight.w500, color: AppColors.fg2);

  /// Apply tabular figures for aligning money / numbers.
  static TextStyle tabular(TextStyle style) =>
      style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
