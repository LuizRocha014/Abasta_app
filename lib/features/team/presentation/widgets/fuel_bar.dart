import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/team_overview.dart';

class FuelBar extends StatelessWidget {
  const FuelBar({super.key, required this.breakdown, required this.fraction});
  final FuelBreakdown breakdown;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(breakdown.fuel.label, style: AppType.small),
            Text(Fmt.money(breakdown.value),
                style: AppType.tabular(AppType.bodyStrong)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: AppRadii.pill,
          child: LinearProgressIndicator(
            value: fraction.clamp(0, 1),
            minHeight: 8,
            backgroundColor: AppColors.slate100,
            valueColor: AlwaysStoppedAnimation(breakdown.fuel.color),
          ),
        ),
      ],
    );
  }
}
