import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/report_data.dart';

/// Vertical bar chart of monthly spend; the last (current) month is highlighted.
class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({super.key, required this.points});
  final List<MonthlyPoint> points;

  @override
  Widget build(BuildContext context) {
    final max = points.fold<double>(0, (m, p) => p.value > m ? p.value : m);
    const chartHeight = 160.0;

    return SizedBox(
      height: chartHeight + 48,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < points.length; i++)
            Expanded(
              child: _Bar(
                point: points[i],
                fraction: max == 0 ? 0 : points[i].value / max,
                height: chartHeight,
                current: i == points.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.point,
    required this.fraction,
    required this.height,
    required this.current,
  });
  final MonthlyPoint point;
  final double fraction;
  final double height;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          Fmt.moneyCompact(point.value).replaceAll(r'R$ ', ''),
          style: AppType.caption.copyWith(
            fontSize: 10,
            color: current ? AppColors.primaryPress : AppColors.fg3,
            fontWeight: current ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 22,
          height: (height * fraction).clamp(4, height),
          decoration: BoxDecoration(
            color: current ? AppColors.primary : AppColors.primary100,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          point.month,
          style: AppType.caption.copyWith(
            color: current ? AppColors.fg1 : AppColors.fg3,
            fontWeight: current ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
