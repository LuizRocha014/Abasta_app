import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/report_data.dart';

/// Donut of fuel distribution with the total in the hole.
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.slices, this.size = 160});
  final List<FuelSlice> slices;
  final double size;

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<double>(0, (s, x) => s + x.value);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(slices, total),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('total',
                  style: AppType.caption.copyWith(
                      color: AppColors.fg2, fontWeight: FontWeight.w600)),
              Text(
                'R\$ ${(total / 1000).toStringAsFixed(1).replaceAll('.', ',')}k',
                style: AppType.tabular(AppType.h3)
                    .copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices, this.total);
  final List<FuelSlice> slices;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 20.0;
    final center = size.center(Offset.zero);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.slate100;
    canvas.drawCircle(center, radius, track);

    var start = -math.pi / 2;
    for (final s in slices) {
      if (total == 0) break;
      final sweep = (s.value / total) * 2 * math.pi;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = s.fuel.color;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.slices != slices;
}
