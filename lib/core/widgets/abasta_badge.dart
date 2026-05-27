import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius_ext.dart';
import '../theme/app_typography.dart';

enum AbastaBadgeVariant { orange, success, danger, info, neutral, warn }

/// Pill badge for statuses / tags.
class AbastaBadge extends StatelessWidget {
  const AbastaBadge({
    super.key,
    required this.label,
    this.variant = AbastaBadgeVariant.neutral,
    this.dot = false,
  });

  final String label;
  final AbastaBadgeVariant variant;
  final bool dot;

  ({Color bg, Color fg}) get _c => switch (variant) {
        AbastaBadgeVariant.orange => (
            bg: AppColors.primary25,
            fg: AppColors.primaryPress
          ),
        AbastaBadgeVariant.success => (
            bg: AppColors.success25,
            fg: AppColors.success
          ),
        AbastaBadgeVariant.danger => (bg: AppColors.danger25, fg: AppColors.danger),
        AbastaBadgeVariant.info => (bg: AppColors.info25, fg: AppColors.info),
        AbastaBadgeVariant.neutral => (
            bg: AppColors.slate100,
            fg: AppColors.slate700
          ),
        AbastaBadgeVariant.warn => (
            bg: AppColors.accent50,
            fg: const Color(0xFF854D0E)
          ),
      };

  @override
  Widget build(BuildContext context) {
    final c = _c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.bg, borderRadius: AppRadii.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: c.fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: AppType.caption.copyWith(
              color: c.fg,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.12,
            ),
          ),
        ],
      ),
    );
  }
}
