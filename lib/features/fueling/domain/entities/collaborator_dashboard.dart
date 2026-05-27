import 'package:equatable/equatable.dart';

import 'fuel_entry.dart';

/// Everything the collaborator home screen needs in one payload.
class CollaboratorDashboard extends Equatable {
  const CollaboratorDashboard({
    required this.monthLabel,
    required this.spent,
    required this.budget,
    required this.deltaReaisVsLastMonth,
    required this.liters,
    required this.avgConsumption,
    required this.entriesCount,
    required this.daysToMonthEnd,
    required this.recentEntries,
  });

  final String monthLabel; // "Maio · 2026"
  final double spent;
  final double budget;
  final double deltaReaisVsLastMonth; // positive = spent less than last month
  final double liters;
  final double avgConsumption; // km/L
  final int entriesCount;
  final int daysToMonthEnd;
  final List<FuelEntry> recentEntries;

  int get budgetUsedPct => ((spent / budget) * 100).round();
  double get freeBudget => budget - spent;

  @override
  List<Object?> get props => [
        monthLabel,
        spent,
        budget,
        deltaReaisVsLastMonth,
        liters,
        avgConsumption,
        entriesCount,
        daysToMonthEnd,
        recentEntries,
      ];
}
