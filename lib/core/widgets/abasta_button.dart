import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius_ext.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AbastaButtonVariant { primary, secondary, ghost, ink }

enum AbastaButtonSize { sm, md, lg }

/// Brand button. Press = scale 0.97; large hit targets for the field audience.
class AbastaButton extends StatefulWidget {
  const AbastaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AbastaButtonVariant.primary,
    this.size = AbastaButtonSize.md,
    this.icon,
    this.iconRight,
    this.fullWidth = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AbastaButtonVariant variant;
  final AbastaButtonSize size;
  final IconData? icon;
  final IconData? iconRight;
  final bool fullWidth;
  final bool loading;

  @override
  State<AbastaButton> createState() => _AbastaButtonState();
}

class _AbastaButtonState extends State<AbastaButton> {
  bool _pressed = false;

  double get _height => switch (widget.size) {
        AbastaButtonSize.sm => 36,
        AbastaButtonSize.md => 48,
        AbastaButtonSize.lg => 56,
      };

  double get _iconSize => widget.size == AbastaButtonSize.lg ? 22 : 18;

  ({Color bg, Color fg, BorderSide border}) get _colors =>
      switch (widget.variant) {
        AbastaButtonVariant.primary => (
            bg: AppColors.primary,
            fg: AppColors.fgOnPrimary,
            border: BorderSide.none,
          ),
        AbastaButtonVariant.secondary => (
            bg: AppColors.surface,
            fg: AppColors.fg1,
            border: const BorderSide(color: AppColors.border1),
          ),
        AbastaButtonVariant.ghost => (
            bg: Colors.transparent,
            fg: AppColors.fg1,
            border: BorderSide.none,
          ),
        AbastaButtonVariant.ink => (
            bg: AppColors.ink,
            fg: AppColors.fgOnInk,
            border: BorderSide.none,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final enabled = widget.onPressed != null && !widget.loading;
    final textStyle = (widget.size == AbastaButtonSize.lg
            ? AppType.h3
            : AppType.bodyStrong)
        .copyWith(color: c.fg, fontWeight: FontWeight.w600);

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 80),
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: enabled ? widget.onPressed : null,
          child: Container(
            height: _height,
            width: widget.fullWidth ? double.infinity : null,
            padding: EdgeInsets.symmetric(
              horizontal: widget.size == AbastaButtonSize.sm
                  ? AppSpacing.x4
                  : AppSpacing.x5,
            ),
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: AppRadii.md,
              border: Border.fromBorderSide(c.border),
            ),
            child: Row(
              mainAxisSize:
                  widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.loading)
                  SizedBox(
                    width: _iconSize,
                    height: _iconSize,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation(c.fg),
                    ),
                  )
                else if (widget.icon != null) ...[
                  Icon(widget.icon, size: _iconSize, color: c.fg),
                  const SizedBox(width: AppSpacing.x2),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
                if (widget.iconRight != null && !widget.loading) ...[
                  const SizedBox(width: AppSpacing.x2),
                  Icon(widget.iconRight, size: _iconSize, color: c.fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
