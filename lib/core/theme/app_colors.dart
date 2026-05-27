import 'package:flutter/material.dart';

/// Abasta color tokens — mirror of `colors_and_type.css`.
///
/// "Cor de posto + clareza de planilha." Warm, high-contrast, never bluish.
abstract final class AppColors {
  // ---- Brand ----
  static const primary = Color(0xFFF97316); // Fuel Orange
  static const primaryHover = Color(0xFFEA580C);
  static const primaryPress = Color(0xFFC2410C);
  static const primary25 = Color(0xFFFFF7ED);
  static const primary50 = Color(0xFFFFEDD5);
  static const primary100 = Color(0xFFFED7AA);

  static const ink = Color(0xFF0F172A); // almost-black, slightly blue
  static const inkHover = Color(0xFF1E293B);

  static const bone = Color(0xFFFAFAF9); // app background
  static const surface = Color(0xFFFFFFFF); // cards

  static const accent = Color(0xFFFACC15); // Sun yellow
  static const accent50 = Color(0xFFFEF9C3);

  // ---- Semantic ----
  static const success = Color(0xFF16A34A);
  static const success25 = Color(0xFFF0FDF4);
  static const success100 = Color(0xFFBBF7D0);

  static const danger = Color(0xFFDC2626);
  static const danger25 = Color(0xFFFEF2F2);
  static const danger100 = Color(0xFFFECACA);

  static const warning = Color(0xFFEA580C);
  static const warning25 = Color(0xFFFFF7ED);

  static const info = Color(0xFF0284C7);
  static const info25 = Color(0xFFF0F9FF);

  // ---- Slate (warm neutrals) ----
  static const slate50 = Color(0xFFFAFAF9);
  static const slate100 = Color(0xFFF5F5F4);
  static const slate200 = Color(0xFFE7E5E4);
  static const slate300 = Color(0xFFD6D3D1);
  static const slate400 = Color(0xFFA8A29E);
  static const slate500 = Color(0xFF78716C);
  static const slate600 = Color(0xFF57534E);
  static const slate700 = Color(0xFF44403C);
  static const slate800 = Color(0xFF292524);
  static const slate900 = Color(0xFF1C1917);

  // ---- Semantic roles ----
  static const fg1 = ink; // primary text
  static const fg2 = slate600; // secondary text
  static const fg3 = slate400; // tertiary / hints
  static const fgOnPrimary = Color(0xFFFFFFFF);
  static const fgOnInk = Color(0xFFFFFFFF);

  static const bg1 = bone; // app bg
  static const bg2 = surface; // card bg
  static const bg3 = slate100; // sunken / muted

  static const border1 = slate200;
  static const border2 = slate300;
  static const borderStrong = ink;
  static const borderFocus = primary;

  /// Highlight gradient allowed on a single hero/destaque card.
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryHover],
  );
}
