import 'package:equatable/equatable.dart';

import '../../../../core/domain/fuel_type.dart';

/// A single registered fueling (the "nota de abastecimento").
class FuelEntry extends Equatable {
  const FuelEntry({
    required this.id,
    required this.userId,
    required this.userName,
    required this.station,
    required this.fuel,
    required this.liters,
    required this.pricePerLiter,
    required this.total,
    required this.km,
    required this.whenLabel,
    required this.dateLabel,
  });

  final String id;
  final String userId;

  /// Name of the person who registered it (used in the team history).
  final String userName;
  final String station;
  final FuelType fuel;
  final double liters;
  final double pricePerLiter;
  final double total;
  final int km;

  /// Relative time as the API delivers it ("há 2 horas", "ontem · 17:08").
  final String whenLabel;

  /// Absolute date label ("25 mai · 14:32").
  final String dateLabel;

  @override
  List<Object?> get props => [id];
}
