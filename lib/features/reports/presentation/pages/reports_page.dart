import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/abasta_button.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/hero_kpi_card.dart';
import '../../../auth/presentation/controllers/session_controller.dart';
import '../../domain/entities/report_data.dart';
import '../providers/reports_providers.dart';
import '../widgets/donut_chart.dart';
import '../widgets/monthly_bar_chart.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(sessionControllerProvider)?.role.isAdmin ?? false;
    final report = ref.watch(reportProvider(isAdmin));

    return SafeArea(
      bottom: false,
      child: AsyncValueView<ReportData>(
        value: report,
        onRetry: () => ref.invalidate(reportProvider(isAdmin)),
        data: (r) => ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
          children: [
            Text(isAdmin ? 'Relatórios' : 'Seus relatórios', style: AppType.h1),
            const SizedBox(height: 4),
            Text(
              isAdmin
                  ? 'Veja como sua frota está gastando ao longo do tempo.'
                  : 'Acompanhe seu gasto e consumo ao longo do tempo.',
              style: AppType.body.copyWith(color: AppColors.fg2),
            ),
            const SizedBox(height: AppSpacing.x4),
            Row(
              children: [
                Expanded(
                  child: AbastaButton(
                    label: 'Últimos 6 meses',
                    variant: AbastaButtonVariant.secondary,
                    icon: AppIcons.calendar,
                    onPressed: () {},
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: AbastaButton(
                    label: isAdmin ? 'Exportar PDF' : 'Baixar resumo',
                    icon: AppIcons.download,
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Relatório gerado e enviado.')),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x5),
            HeroKpiCard(
              label: isAdmin ? 'Total da empresa · maio' : 'Seu gasto · maio',
              value: Fmt.money(r.lastMonthValue),
              deltaText: isAdmin
                  ? '35% menos que a média de 6 meses'
                  : '12% menos que abril',
              sideStats: [
                HeroSideStat(Fmt.moneyCompact(r.total6Months), 'total · 6 meses'),
                HeroSideStat(Fmt.moneyCompact(r.monthlyAvg), 'média mensal'),
                HeroSideStat('${r.scopeCount}',
                    isAdmin ? 'colaboradores' : 'veículo'),
              ],
            ),
            const SizedBox(height: AppSpacing.x5),
            _ChartCard(report: r, isAdmin: isAdmin),
            const SizedBox(height: AppSpacing.x4),
            _DistributionCard(report: r),
            const SizedBox(height: AppSpacing.x4),
            _TopStationsCard(stations: r.topStations),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.report, required this.isAdmin});
  final ReportData report;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gasto mensal', style: AppType.h3),
                    Text('total dos últimos 6 meses · ${Fmt.money(report.total6Months)}',
                        style: AppType.caption),
                  ],
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(isAdmin ? 'Total empresa' : 'Seu gasto',
                      style: AppType.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x4),
          MonthlyBarChart(points: report.monthly),
        ],
      ),
    );
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({required this.report});
  final ReportData report;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Distribuição por combustível', style: AppType.h3),
          const SizedBox(height: AppSpacing.x4),
          Center(child: DonutChart(slices: report.fuelSlices)),
          const SizedBox(height: AppSpacing.x4),
          for (final s in report.fuelSlices)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: s.fuel.color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  Expanded(child: Text(s.fuel.label, style: AppType.small)),
                  Text(Fmt.money(s.value),
                      style: AppType.tabular(AppType.bodyStrong)),
                  const SizedBox(width: AppSpacing.x3),
                  SizedBox(
                    width: 36,
                    child: Text('${s.pct}%',
                        textAlign: TextAlign.right, style: AppType.caption),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TopStationsCard extends StatelessWidget {
  const _TopStationsCard({required this.stations});
  final List<StationStat> stations;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top postos', style: AppType.h3),
          const SizedBox(height: AppSpacing.x3),
          for (var i = 0; i < stations.length; i++) ...[
            Row(
              children: [
                SizedBox(
                  width: 18,
                  child: Text('${i + 1}',
                      style: AppType.small.copyWith(
                          color: AppColors.fg3, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      color: AppColors.bg3, borderRadius: AppRadii.sm),
                  child: const Icon(AppIcons.mapPin,
                      size: 18, color: AppColors.fg2),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stations[i].name,
                          style: AppType.bodyStrong,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text('${stations[i].visits} visitas neste mês',
                          style: AppType.caption),
                    ],
                  ),
                ),
                Text(Fmt.money(stations[i].value),
                    style: AppType.tabular(AppType.bodyStrong)),
              ],
            ),
            if (i < stations.length - 1) const Divider(height: AppSpacing.x4),
          ],
        ],
      ),
    );
  }
}
