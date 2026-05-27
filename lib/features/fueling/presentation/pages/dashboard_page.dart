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
import '../../../../core/widgets/abasta_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/controllers/session_controller.dart';
import '../../domain/entities/collaborator_dashboard.dart';
import '../providers/fueling_providers.dart';
import '../widgets/budget_ring.dart';
import '../widgets/entry_tile.dart';
import '../widgets/stat_tile.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider);
    final dash = ref.watch(dashboardProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => ref.refresh(dashboardProvider.future),
        child: AsyncValueView<CollaboratorDashboard>(
          value: dash,
          onRetry: () => ref.invalidate(dashboardProvider),
          data: (d) => ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
            children: [
              _Greeting(name: user?.firstName ?? '', month: d.monthLabel),
              const SizedBox(height: AppSpacing.x5),
              _SpentHero(dash: d),
              const SizedBox(height: AppSpacing.x3),
              _BudgetCard(dash: d),
              const SizedBox(height: AppSpacing.x5),
              _StatsRow(dash: d),
              const SizedBox(height: AppSpacing.x6),
              SectionHeader(
                title: 'Últimos abastecimentos',
                actionLabel: 'Ver todos',
                onAction: () => context.go(AppRoutes.history),
              ),
              const SizedBox(height: AppSpacing.x3),
              AbastaCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x3, vertical: AppSpacing.x1),
                child: Column(
                  children: [
                    for (var i = 0; i < d.recentEntries.length; i++) ...[
                      EntryTile(
                        entry: d.recentEntries[i],
                        onTap: () => context.go(AppRoutes.history),
                      ),
                      if (i < d.recentEntries.length - 1)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x5),
              const _TipCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name, required this.month});
  final String name;
  final String month;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(month.toUpperCase(),
                  style: AppType.caption.copyWith(
                      color: AppColors.primaryPress,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4)),
              const SizedBox(height: 2),
              Text('Oi, $name!', style: AppType.h1),
              const SizedBox(height: 4),
              Text('Você está dentro do orçamento esse mês. Continua assim.',
                  style: AppType.body.copyWith(color: AppColors.fg2)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.x3),
        GestureDetector(
          onTap: () => context.go(AppRoutes.settings),
          child: AbastaAvatar(name: name, size: 44),
        ),
      ],
    );
  }
}

class _SpentHero extends StatelessWidget {
  const _SpentHero({required this.dash});
  final CollaboratorDashboard dash;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.x5),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadii.lg,
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              right: -16,
              bottom: -28,
              child: Icon(AppIcons.fuel,
                  size: 120, color: Colors.white.withValues(alpha: 0.12)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Seu gasto · maio',
                    style: AppType.small
                        .copyWith(color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 6),
                Text(
                  Fmt.money(dash.spent),
                  style: AppType.tabular(AppType.display).copyWith(
                      color: Colors.white, fontSize: 44, height: 1.0),
                ),
                const SizedBox(height: AppSpacing.x3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(AppIcons.trendingDown, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      '${Fmt.moneyCompact(dash.deltaReaisVsLastMonth)} a menos que abril',
                      style: AppType.small.copyWith(color: Colors.white),
                    ),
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

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.dash});
  final CollaboratorDashboard dash;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      child: Row(
        children: [
          BudgetRing(pct: dash.budgetUsedPct, size: 110),
          const SizedBox(width: AppSpacing.x4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Orçamento do mês', style: AppType.caption),
                const SizedBox(height: 2),
                Text(Fmt.money(dash.freeBudget),
                    style: AppType.tabular(AppType.h2)),
                Text('livres de ${Fmt.money(dash.budget)}',
                    style: AppType.small.copyWith(color: AppColors.fg2)),
                const SizedBox(height: AppSpacing.x3),
                Row(
                  children: [
                    const Icon(AppIcons.calendar,
                        size: 14, color: AppColors.fg3),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'faltam ${dash.daysToMonthEnd} dias pra fechar maio',
                        style: AppType.caption,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.dash});
  final CollaboratorDashboard dash;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: AppIcons.fuel,
            iconBg: AppColors.primary25,
            iconFg: AppColors.primaryPress,
            value: Fmt.liters(dash.liters),
            label: 'abastecidos',
          ),
        ),
        const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: StatTile(
            icon: AppIcons.gauge,
            iconBg: AppColors.success25,
            iconFg: AppColors.success,
            value: dash.avgConsumption.toStringAsFixed(1).replaceAll('.', ','),
            unit: 'km/L',
            label: 'consumo médio',
          ),
        ),
        const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: StatTile(
            icon: AppIcons.receipt,
            iconBg: AppColors.info25,
            iconFg: AppColors.info,
            value: '${dash.entriesCount}',
            label: 'notas no mês',
          ),
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x4),
      decoration: BoxDecoration(
        color: AppColors.accent50,
        borderRadius: AppRadii.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadii.sm,
            ),
            child: const Icon(AppIcons.sparkles,
                size: 18, color: Color(0xFF854D0E)),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dica do mês',
                    style: AppType.bodyStrong
                        .copyWith(color: const Color(0xFF854D0E))),
                const SizedBox(height: 2),
                Text(
                  'Quando registrar, anote o KM do painel. Em 2 abastecimentos a gente já calcula seu consumo real.',
                  style: AppType.small.copyWith(color: const Color(0xFF854D0E)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
