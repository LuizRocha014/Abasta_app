import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/team_overview.dart';

class AlertTile extends StatelessWidget {
  const AlertTile({super.key, required this.alert});
  final TeamAlert alert;

  ({Color bg, Color fg, IconData icon}) get _style => switch (alert.severity) {
        AlertSeverity.danger => (
            bg: AppColors.danger25,
            fg: AppColors.danger,
            icon: AppIcons.alertCircle,
          ),
        AlertSeverity.warn => (
            bg: AppColors.accent50,
            fg: const Color(0xFF854D0E),
            icon: AppIcons.receipt,
          ),
        AlertSeverity.success => (
            bg: AppColors.success25,
            fg: AppColors.success,
            icon: AppIcons.trendingDown,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final s = _style;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: s.bg, borderRadius: AppRadii.sm),
          child: Icon(s.icon, size: 18, color: s.fg),
        ),
        const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(alert.title, style: AppType.bodyStrong),
              Text(alert.subtitle,
                  style: AppType.small.copyWith(color: AppColors.fg2)),
            ],
          ),
        ),
      ],
    );
  }
}
