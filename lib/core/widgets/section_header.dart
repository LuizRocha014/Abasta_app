import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// "Section title" + optional trailing "Ver todos →" link.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(title, style: AppType.h3)),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!,
                    style: AppType.small.copyWith(color: AppColors.primary)),
                const SizedBox(width: 4),
                const Icon(AppIcons.arrowRight, size: 14),
              ],
            ),
          ),
      ],
    );
  }
}
