import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../error/failure.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'abasta_button.dart';

/// Renders [value]'s data, or a branded loading / error placeholder.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.x9),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.cloudOff,
                  size: 32, color: AppColors.fg3),
              const SizedBox(height: AppSpacing.x3),
              Text(
                error is Failure
                    ? error.message
                    : 'Não consegui carregar agora.',
                textAlign: TextAlign.center,
                style: AppType.body.copyWith(color: AppColors.fg2),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.x4),
                AbastaButton(
                  label: 'Tentar de novo',
                  variant: AbastaButtonVariant.secondary,
                  icon: AppIcons.refresh,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
