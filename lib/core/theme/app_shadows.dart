import 'package:flutter/material.dart';

/// Warm elevation shadows (never bluish). Three levels only.
abstract final class AppShadows {
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0D0F172A), // rgba(15,23,42,.05)
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x140F172A), // rgba(15,23,42,.08)
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x1F0F172A), // rgba(15,23,42,.12)
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];
}
