import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/abasta_badge.dart';
import '../../domain/entities/fuel_entry.dart';
import 'fuel_glyph.dart';

/// One fueling in a list. Adapts its metadata line and trailing affordance to
/// the context it's shown in (dashboard, history, team history, user detail).
class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    this.onTap,
    this.showUser = false,
    this.trailing = EntryTileTrailing.chevron,
  });

  final FuelEntry entry;
  final VoidCallback? onTap;

  /// Prefix the meta line with the collaborator name (team views).
  final bool showUser;
  final EntryTileTrailing trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            FuelGlyph(fuel: entry.fuel),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.station,
                      style: AppType.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    _meta,
                    style: AppType.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.money(entry.total),
                    style: AppType.tabular(AppType.bodyStrong)),
                const SizedBox(height: 2),
                _trailingWidget(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String get _meta {
    final prefix = showUser && entry.userName.isNotEmpty
        ? '${entry.userName} · '
        : '';
    return '$prefix${entry.fuel.label} · ${Fmt.liters(entry.liters)} · ${entry.dateLabel}';
  }

  Widget _trailingWidget() {
    switch (trailing) {
      case EntryTileTrailing.chevron:
        return const Icon(AppIcons.chevronRight, size: 16, color: AppColors.fg3);
      case EntryTileTrailing.km:
        return Text(Fmt.km(entry.km), style: AppType.caption);
      case EntryTileTrailing.registered:
        return const AbastaBadge(
          label: 'Registrado',
          variant: AbastaBadgeVariant.success,
          dot: true,
        );
    }
  }
}

enum EntryTileTrailing { chevron, km, registered }
