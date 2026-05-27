import 'package:equatable/equatable.dart';

import '../../../../core/domain/fuel_type.dart';

class MonthlyPoint extends Equatable {
  const MonthlyPoint({required this.month, required this.value});
  final String month;
  final double value;
  @override
  List<Object?> get props => [month, value];
}

class FuelSlice extends Equatable {
  const FuelSlice({required this.fuel, required this.value, required this.pct});
  final FuelType fuel;
  final double value;
  final int pct;
  @override
  List<Object?> get props => [fuel, value, pct];
}

class StationStat extends Equatable {
  const StationStat({
    required this.name,
    required this.visits,
    required this.value,
  });
  final String name;
  final int visits;
  final double value;
  @override
  List<Object?> get props => [name, visits, value];
}

/// Report payload. [isAdmin] drives which copy/labels the screen shows; the
/// figures are already scaled to the role by the data layer.
class ReportData extends Equatable {
  const ReportData({
    required this.isAdmin,
    required this.lastMonthValue,
    required this.total6Months,
    required this.monthlyAvg,
    required this.scopeCount,
    required this.monthly,
    required this.fuelSlices,
    required this.topStations,
  });

  final bool isAdmin;
  final double lastMonthValue;
  final double total6Months;
  final double monthlyAvg;

  /// 6 collaborators (admin) or 1 vehicle (collaborator).
  final int scopeCount;
  final List<MonthlyPoint> monthly;
  final List<FuelSlice> fuelSlices;
  final List<StationStat> topStations;

  @override
  List<Object?> get props =>
      [isAdmin, lastMonthValue, total6Months, monthly, fuelSlices, topStations];
}
