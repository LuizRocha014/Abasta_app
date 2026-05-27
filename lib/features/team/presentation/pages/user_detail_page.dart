import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/abasta_avatar.dart';
import '../../../../core/widgets/abasta_badge.dart';
import '../../../../core/widgets/abasta_button.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../fueling/presentation/widgets/entry_tile.dart';
import '../../domain/entities/member_detail.dart';
import '../../domain/entities/team_member.dart';
import '../providers/team_providers.dart';

class UserDetailPage extends ConsumerWidget {
  const UserDetailPage({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(memberDetailProvider(memberId));

    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: SafeArea(
        child: AsyncValueView<MemberDetail>(
          value: detail,
          onRetry: () => ref.invalidate(memberDetailProvider(memberId)),
          data: (d) => ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5, AppSpacing.x2, AppSpacing.x5, AppSpacing.x6),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRoutes.team),
                    icon: const Icon(AppIcons.arrowLeft, color: AppColors.fg1),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      shape:
                          RoundedRectangleBorder(borderRadius: AppRadii.sm),
                      side: const BorderSide(color: AppColors.border1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x4),
              Row(
                children: [
                  AbastaAvatar(name: d.member.name, size: 56),
                  const SizedBox(width: AppSpacing.x4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.member.name, style: AppType.h1),
                        Text('${d.member.role} · ${d.member.vehicle}',
                            style: AppType.body
                                .copyWith(color: AppColors.fg2)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x4),
              Row(
                children: [
                  Expanded(
                    child: AbastaButton(
                      label: 'Mensagem',
                      variant: AbastaButtonVariant.secondary,
                      icon: AppIcons.mail,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x3),
                  Expanded(
                    child: AbastaButton(
                      label: 'Baixar',
                      variant: AbastaButtonVariant.ink,
                      icon: AppIcons.download,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x5),
              _Kpis(member: d.member),
              const SizedBox(height: AppSpacing.x5),
              AbastaCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4, vertical: AppSpacing.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Abastecimentos · maio', style: AppType.h3),
                        AbastaBadge(label: '${d.entries.length} notas'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    for (var i = 0; i < d.entries.length; i++) ...[
                      EntryTile(
                        entry: d.entries[i],
                        trailing: EntryTileTrailing.registered,
                      ),
                      if (i < d.entries.length - 1) const Divider(height: 1),
                    ],
                    if (d.entries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.x5),
                        child: Text(
                          'Nenhum abastecimento neste mês.',
                          style: AppType.small.copyWith(color: AppColors.fg2),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.member});
  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final up = member.deltaPct > 0;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                label: 'Gasto · maio',
                value: Fmt.money(member.total),
                footer: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(up ? AppIcons.trendingUp : AppIcons.trendingDown,
                        size: 12,
                        color: up ? AppColors.danger : AppColors.success),
                    const SizedBox(width: 2),
                    Text('${member.deltaPct.abs()}% vs abril',
                        style: AppType.caption.copyWith(
                            color: up ? AppColors.danger : AppColors.success)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: _KpiCard(
                label: 'Litros · maio',
                value: Fmt.liters(member.liters),
                footer: Text(
                    '${Fmt.pricePerLiter(member.avgPricePerLiter)} R\$/L médio',
                    style: AppType.caption),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                label: 'Notas',
                value: '${member.entries}',
                footer: Text(
                    '~${Fmt.moneyCompact(member.avgPerEntry)} por nota',
                    style: AppType.caption),
              ),
            ),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: _KpiCard(
                label: 'Consumo médio',
                value: Fmt.kmPerLiter(member.estConsumption),
                footer: Text('estimado pelo histórico',
                    style: AppType.caption),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard(
      {required this.label, required this.value, required this.footer});
  final String label;
  final String value;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppType.caption),
          const SizedBox(height: 4),
          Text(value, style: AppType.tabular(AppType.h2)),
          const SizedBox(height: 6),
          footer,
        ],
      ),
    );
  }
}
