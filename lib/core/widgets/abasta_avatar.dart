import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// Circle avatar with colored initials (no photo source needed).
class AbastaAvatar extends StatelessWidget {
  const AbastaAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  static const _palette = [
    Color(0xFFF97316),
    Color(0xFF0F172A),
    Color(0xFF16A34A),
    Color(0xFF0284C7),
    Color(0xFFDC2626),
    Color(0xFF7C3AED),
    Color(0xFF0891B2),
  ];

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final code = name.isEmpty ? 0 : name.codeUnitAt(0);
    final color = _palette[code % _palette.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: AppType.bodyStrong.copyWith(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.02,
        ),
      ),
    );
  }
}
