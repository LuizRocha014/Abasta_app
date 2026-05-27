import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/fuel_type.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../../core/widgets/abasta_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../auth/presentation/controllers/session_controller.dart';
import '../../domain/entities/fuel_entry.dart';
import '../providers/fueling_providers.dart';
import '../widgets/entry_tile.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  String _period = 'mai';
  FuelType? _fuel; // null = Todos
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(sessionControllerProvider)?.role.isAdmin ?? false;
    final entries = ref.watch(entriesProvider(isAdmin));

    return SafeArea(
      bottom: false,
      child: AsyncValueView<List<FuelEntry>>(
        value: entries,
        onRetry: () => ref.invalidate(entriesProvider(isAdmin)),
        data: (all) {
          final filtered = all.where((e) {
            final byFuel = _fuel == null || e.fuel == _fuel;
            final bySearch = _search.isEmpty ||
                e.station.toLowerCase().contains(_search.toLowerCase());
            return byFuel && bySearch;
          }).toList();

          final total = filtered.fold<double>(0, (s, e) => s + e.total);
          final liters = filtered.fold<double>(0, (s, e) => s + e.liters);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
            children: [
              Text('Histórico', style: AppType.h1),
              const SizedBox(height: 4),
              Text(
                isAdmin
                    ? 'Todos os abastecimentos da equipe.'
                    : 'Seus abastecimentos.',
                style: AppType.body.copyWith(color: AppColors.fg2),
              ),
              const SizedBox(height: AppSpacing.x5),
              _Filters(
                period: _period,
                fuel: _fuel,
                onPeriod: (p) => setState(() => _period = p),
                onFuel: (f) => setState(() => _fuel = f),
                onSearch: (s) => setState(() => _search = s),
              ),
              const SizedBox(height: AppSpacing.x4),
              _SummaryStrip(
                count: filtered.length,
                liters: liters,
                total: total,
              ),
              const SizedBox(height: AppSpacing.x4),
              if (filtered.isEmpty)
                const _Empty()
              else
                AbastaCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x3, vertical: AppSpacing.x1),
                  child: Column(
                    children: [
                      for (var i = 0; i < filtered.length; i++) ...[
                        EntryTile(
                          entry: filtered[i],
                          showUser: isAdmin,
                          trailing: EntryTileTrailing.km,
                        ),
                        if (i < filtered.length - 1) const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.period,
    required this.fuel,
    required this.onPeriod,
    required this.onFuel,
    required this.onSearch,
  });

  final String period;
  final FuelType? fuel;
  final ValueChanged<String> onPeriod;
  final ValueChanged<FuelType?> onFuel;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Período', style: AppType.caption),
          const SizedBox(height: 6),
          _Segment<String>(
            values: const ['mar', 'abr', 'mai', '3 meses'],
            labels: const ['mar', 'abr', 'mai', '3 meses'],
            selected: period,
            onChanged: onPeriod,
          ),
          const SizedBox(height: AppSpacing.x3),
          Text('Combustível', style: AppType.caption),
          const SizedBox(height: 6),
          _Segment<FuelType?>(
            values: [null, ...FuelType.values.take(3)],
            labels: const ['Todos', 'Gasolina', 'Etanol', 'Diesel S-10'],
            selected: fuel,
            onChanged: onFuel,
          ),
          const SizedBox(height: AppSpacing.x3),
          AbastaTextField(
            icon: AppIcons.search,
            hint: 'Buscar posto',
            onChanged: onSearch,
          ),
        ],
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < values.length; i++) ...[
            _chip(values[i], labels[i]),
            if (i < values.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _chip(T value, String label) {
    final active = value == selected;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary25 : AppColors.bg3,
          borderRadius: AppRadii.pill,
          border: Border.all(
              color: active ? AppColors.primary : Colors.transparent),
        ),
        child: Text(
          label,
          style: AppType.small.copyWith(
            color: active ? AppColors.primaryPress : AppColors.fg2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip(
      {required this.count, required this.liters, required this.total});
  final int count;
  final double liters;
  final double total;

  @override
  Widget build(BuildContext context) {
    Widget cell(String value, String label, {Color? color}) => Expanded(
          child: Column(
            children: [
              Text(value,
                  style: AppType.tabular(AppType.bodyStrong)
                      .copyWith(color: color)),
              Text(label, style: AppType.caption),
            ],
          ),
        );

    return Row(
      children: [
        cell('$count', 'abastecimentos'),
        cell(Fmt.liters(liters), 'litros'),
        cell(Fmt.money(total), 'total', color: AppColors.primary),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x8),
      child: Column(
        children: [
          const Icon(AppIcons.receipt,
              size: 32, color: AppColors.fg3),
          const SizedBox(height: AppSpacing.x3),
          Text('Nada por aqui ainda.', style: AppType.bodyStrong),
          const SizedBox(height: 2),
          Text('Ajuste os filtros ou registre um novo abastecimento.',
              textAlign: TextAlign.center,
              style: AppType.small.copyWith(color: AppColors.fg2)),
        ],
      ),
    );
  }
}
