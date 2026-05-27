import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';

import '../../../../core/domain/fuel_type.dart';

/// Rounded-square fuel icon tinted by fuel type — the leading glyph on entries.
class FuelGlyph extends StatelessWidget {
  const FuelGlyph({super.key, required this.fuel, this.size = 44});

  final FuelType fuel;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fuel.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      alignment: Alignment.center,
      child: Icon(
        AppIcons.fuel,
        size: size * 0.45,
        color: fuel.color,
      ),
    );
  }
}
