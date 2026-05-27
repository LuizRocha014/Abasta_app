import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// A faithful native mock of the fiscal receipt (the SVG version is mostly
/// `<text>`, which flutter_svg can't render). Shown inside the capture frame.
class SampleReceipt extends StatelessWidget {
  const SampleReceipt({super.key});

  static const _mono = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: ['Courier New', 'monospace'],
    fontSize: 11,
    color: AppColors.ink,
  );

  TextStyle get _muted => _mono.copyWith(color: AppColors.slate500, fontSize: 10);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('POSTO SHELL CENTRO',
              style: _mono.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text('CNPJ 12.345.678/0001-90', style: _muted),
          const _DashLine(),
          _row('GASOLINA COMUM', '', bold: false),
          _row('38,500 L  x  R\$ 5,89', r'R$ 226,75', boldRight: true),
          const _DashLine(),
          _row('SUBTOTAL', '226,75'),
          _row('DESCONTO', '0,00'),
          const Divider(color: AppColors.ink, thickness: 1, height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TOTAL',
                  style: _mono.copyWith(fontWeight: FontWeight.w700, fontSize: 12)),
              Text(r'R$ 226,75',
                  style: _mono.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14)),
            ],
          ),
          const _DashLine(),
          Text('25/05/2026  14:32', style: _muted),
          Text('CUPOM 000124', style: _muted),
          const SizedBox(height: 10),
          Container(height: 14, color: AppColors.ink),
        ],
      ),
    );
  }

  Widget _row(String left, String right,
      {bool bold = false, bool boldRight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(left,
                style: bold
                    ? _mono.copyWith(fontWeight: FontWeight.w700)
                    : _muted),
          ),
          if (right.isNotEmpty)
            Text(right,
                style: _mono.copyWith(
                    fontWeight: boldRight ? FontWeight.w700 : FontWeight.w400)),
        ],
      ),
    );
  }
}

class _DashLine extends StatelessWidget {
  const _DashLine();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, c) {
          final count = (c.maxWidth / 6).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              count,
              (_) => Container(width: 3, height: 1, color: AppColors.border1),
            ),
          );
        },
      ),
    );
  }
}
