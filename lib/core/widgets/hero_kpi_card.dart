import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius_ext.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class HeroSideStat {
  const HeroSideStat(this.value, this.label);
  final String value;
  final String label;
}

/// Ink hero card: a big orange KPI, a downward-trend delta line, and a row of
/// secondary stats. Used sparingly (manager overview, reports).
class HeroKpiCard extends StatelessWidget {
  const HeroKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.deltaText,
    required this.sideStats,
  });

  final String label;
  final String value;
  final String deltaText;
  final List<HeroSideStat> sideStats;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.x5),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: AppRadii.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AppType.small
                  .copyWith(color: Colors.white.withValues(alpha: 0.7))),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppType.tabular(AppType.display).copyWith(
                color: AppColors.primary, fontSize: 40, height: 1.05),
          ),
          const SizedBox(height: AppSpacing.x2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.trendingDown, size: 16, color: AppColors.success),
              const SizedBox(width: 6),
              Flexible(
                child: Text(deltaText,
                    style: AppType.small.copyWith(color: AppColors.success100)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x5),
          Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
          const SizedBox(height: AppSpacing.x4),
          Row(
            children: [
              for (final s in sideStats)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.value,
                          style: AppType.tabular(AppType.bodyStrong)
                              .copyWith(color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(s.label,
                          style: AppType.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
