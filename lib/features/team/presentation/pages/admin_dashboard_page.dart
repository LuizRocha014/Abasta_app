import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/abasta_button.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/hero_kpi_card.dart';
import '../../domain/entities/team_overview.dart';
import '../providers/team_providers.dart';
import '../widgets/alert_tile.dart';
import '../widgets/fuel_bar.dart';
import '../widgets/rank_row.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(teamOverviewProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => ref.refresh(teamOverviewProvider.future),
        child: AsyncValueView<TeamOverview>(
          value: overview,
          onRetry: () => ref.invalidate(teamOverviewProvider),
          data: (o) => ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
            children: [
              Text('Equipe · maio', style: AppType.h1),
              const SizedBox(height: 4),
              Text(
                '${o.activeCount} colaboradores ativos · conta na ${o.accountName}',
                style: AppType.body.copyWith(color: AppColors.fg2),
              ),
              const SizedBox(height: AppSpacing.x4),
              Row(
                children: [
                  Expanded(
                    child: AbastaButton(
                      label: 'Maio 2026',
                      variant: AbastaButtonVariant.secondary,
                      icon: AppIcons.calendar,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x3),
                  Expanded(
                    child: AbastaButton(
                      label: 'Baixar relatório',
                      icon: AppIcons.download,
                      onPressed: () => _snack(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x5),
              HeroKpiCard(
                label: 'Total da empresa · maio',
                value: Fmt.money(o.totalSpent),
                deltaText:
                    '${Fmt.moneyCompact(o.deltaReaisVsLastMonth)} a menos que abril',
                sideStats: [
                  HeroSideStat('${o.totalLiters.toStringAsFixed(0)} L',
                      'total abastecido'),
                  HeroSideStat('${o.totalEntries}', 'notas registradas'),
                  HeroSideStat(Fmt.moneyCompact(o.avgPerEntry), 'média/nota'),
                ],
              ),
              const SizedBox(height: AppSpacing.x5),
              _RankingCard(overview: o),
              const SizedBox(height: AppSpacing.x4),
              _AlertsCard(alerts: o.alerts),
              const SizedBox(height: AppSpacing.x4),
              _FuelCard(breakdown: o.fuelBreakdown),
            ],
          ),
        ),
      ),
    );
  }

  void _snack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Relatório enviado para seu e-mail.')),
    );
  }
}

class _RankingCard extends StatelessWidget {
  const _RankingCard({required this.overview});
  final TeamOverview overview;

  @override
  Widget build(BuildContext context) {
    final ranking = overview.ranking;
    // Maior gasto (>0) para normalizar as barras; evita divisão por zero.
    final top = ranking.isEmpty ? 0.0 : ranking.first.total;
    return AbastaCard(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4, vertical: AppSpacing.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quem gastou mais', style: AppType.h3),
          Text('ordem decrescente · maio', style: AppType.caption),
          const SizedBox(height: AppSpacing.x3),
          if (ranking.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.x4),
              child: Text(
                'Nenhum colaborador com abastecimentos ainda.',
                style: AppType.small.copyWith(color: AppColors.fg2),
              ),
            )
          else
            for (var i = 0; i < ranking.length; i++) ...[
              RankRow(
                position: i + 1,
                member: ranking[i],
                fraction: top <= 0 ? 0 : ranking[i].total / top,
                onTap: () =>
                    context.push(AppRoutes.memberDetailPath(ranking[i].id)),
              ),
              if (i < ranking.length - 1) const Divider(height: AppSpacing.x4),
            ],
        ],
      ),
    );
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.alerts});
  final List<TeamAlert> alerts;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Alertas', style: AppType.h3),
          const SizedBox(height: AppSpacing.x3),
          for (var i = 0; i < alerts.length; i++) ...[
            AlertTile(alert: alerts[i]),
            if (i < alerts.length - 1) const SizedBox(height: AppSpacing.x4),
          ],
        ],
      ),
    );
  }
}

class _FuelCard extends StatelessWidget {
  const _FuelCard({required this.breakdown});
  final List<FuelBreakdown> breakdown;

  @override
  Widget build(BuildContext context) {
    final max = breakdown.fold<double>(0, (m, f) => f.value > m ? f.value : m);
    return AbastaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Por combustível', style: AppType.h3),
          const SizedBox(height: AppSpacing.x4),
          if (breakdown.isEmpty)
            Text('Sem dados de combustível ainda.',
                style: AppType.small.copyWith(color: AppColors.fg2))
          else
            for (var i = 0; i < breakdown.length; i++) ...[
              FuelBar(
                breakdown: breakdown[i],
                fraction: max <= 0 ? 0 : breakdown[i].value / max,
              ),
              if (i < breakdown.length - 1) const SizedBox(height: AppSpacing.x4),
            ],
        ],
      ),
    );
  }
}
