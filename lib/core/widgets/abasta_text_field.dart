import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Labelled input matching the design system: optional leading icon, hint and
/// error text below.
class AbastaTextField extends StatelessWidget {
  const AbastaTextField({
    super.key,
    this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.icon,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
  });

  final String? label;
  final String? hint;
  final String? helper;
  final String? errorText;
  final IconData? icon;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: AppType.small.copyWith(color: AppColors.fg1)),
          const SizedBox(height: AppSpacing.x2),
        ],
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          onChanged: onChanged,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          style: AppType.body,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: icon == null
                ? null
                : Icon(icon, size: 18, color: AppColors.fg3),
            prefixIconConstraints: const BoxConstraints(minWidth: 42),
          ),
        ),
        if (helper != null && errorText == null) ...[
          const SizedBox(height: AppSpacing.x1),
          Text(helper!, style: AppType.caption),
        ],
      ],
    );
  }
}
