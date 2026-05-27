import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Fuel types available at the pump. Shared across fueling, team and reports.
///
/// [apiValue] is the stable identifier exchanged with the backend; [label] is
/// the human string the design system shows.
enum FuelType {
  gasolina('GASOLINA', 'Gasolina', AppColors.primary),
  etanol('ETANOL', 'Etanol', AppColors.accent),
  dieselS10('DIESEL_S10', 'Diesel S-10', AppColors.ink),
  gnv('GNV', 'GNV', AppColors.info);

  const FuelType(this.apiValue, this.label, this.color);

  final String apiValue;
  final String label;
  final Color color;

  /// Parse the value coming from the API (falls back to gasolina).
  static FuelType fromApi(String? value) {
    return FuelType.values.firstWhere(
      (f) => f.apiValue == value || f.label == value,
      orElse: () => FuelType.gasolina,
    );
  }
}
