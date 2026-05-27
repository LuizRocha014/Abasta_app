import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius_ext.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// White surface over the bone background: visible border + soft shadow
/// (never shadow alone — more legible on mobile in the sun).
class AbastaCard extends StatelessWidget {
  const AbastaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.x5),
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.md,
        border: Border.all(color: borderColor ?? AppColors.border1),
        boxShadow: AppShadows.sm,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.md,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.md,
        child: card,
      ),
    );
  }
}
