import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/abasta_avatar.dart';
import '../../domain/entities/team_member.dart';

/// A row in the "Quem gastou mais" ranking: position, avatar, name + meta +
/// progress bar, spend and delta.
class RankRow extends StatelessWidget {
  const RankRow({
    super.key,
    required this.position,
    required this.member,
    required this.fraction,
    this.onTap,
  });

  final int position;
  final TeamMember member;
  final double fraction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final up = member.deltaPct > 0;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 18,
              child: Text('$position',
                  style: AppType.small.copyWith(
                      color: AppColors.fg3, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            AbastaAvatar(name: member.name, size: 36),
            const SizedBox(width: AppSpacing.x4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name,
                      style: AppType.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text('${member.role} · ${member.vehicle} · ${member.entries} notas',
                      style: AppType.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: AppRadii.pill,
                    child: LinearProgressIndicator(
                      value: fraction.clamp(0, 1),
                      minHeight: 6,
                      backgroundColor: AppColors.slate100,
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.money(member.total),
                    style: AppType.tabular(AppType.bodyStrong)),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(up ? AppIcons.trendingUp : AppIcons.trendingDown,
                        size: 12,
                        color: up ? AppColors.danger : AppColors.success),
                    const SizedBox(width: 2),
                    Text('${member.deltaPct.abs()}% vs abr',
                        style: AppType.caption.copyWith(
                            color: up ? AppColors.danger : AppColors.success)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
