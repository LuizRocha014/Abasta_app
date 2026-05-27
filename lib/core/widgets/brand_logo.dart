import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Abasta wordmark: the fuel-drop mark inside an ink tile + "abasta" text.
///
/// Rebuilt natively (rather than rendering the full logo SVG) because the
/// source SVG draws the wordmark with `<text>`, which flutter_svg can't render.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 32, this.light = false});

  final double height;

  /// White wordmark for dark surfaces.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final markSize = height * 1.05;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: markSize),
        SizedBox(width: height * 0.32),
        Text(
          'abasta',
          style: GoogleFonts.plusJakartaSans(
            fontSize: height * 0.72,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: light ? Colors.white : AppColors.ink,
          ),
        ),
      ],
    );
  }
}

/// The isolated mark (fuel drop "A" on an ink rounded tile).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36, this.tile = true});

  final double size;
  final bool tile;

  @override
  Widget build(BuildContext context) {
    final glyph = SvgPicture.asset(
      'assets/images/mark-abasta.svg',
      width: size * 0.62,
      height: size * 0.62,
    );
    if (!tile) return SizedBox.square(dimension: size, child: glyph);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppSpacing.x2),
      ),
      alignment: Alignment.center,
      child: glyph,
    );
  }
}
