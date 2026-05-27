import 'package:equatable/equatable.dart';

import '../../../../core/domain/fuel_type.dart';
import 'team_member.dart';

enum AlertSeverity { danger, warn, success }

class TeamAlert extends Equatable {
  const TeamAlert({
    required this.severity,
    required this.title,
    required this.subtitle,
  });

  final AlertSeverity severity;
  final String title;
  final String subtitle;

  @override
  List<Object?> get props => [severity, title, subtitle];
}

class FuelBreakdown extends Equatable {
  const FuelBreakdown({required this.fuel, required this.value});
  final FuelType fuel;
  final double value;

  @override
  List<Object?> get props => [fuel, value];
}

/// Everything the manager "Equipe" screen shows in one payload.
class TeamOverview extends Equatable {
  const TeamOverview({
    required this.monthLabel,
    required this.accountName,
    required this.activeCount,
    required this.totalSpent,
    required this.totalLiters,
    required this.totalEntries,
    required this.deltaReaisVsLastMonth,
    required this.members,
    required this.alerts,
    required this.fuelBreakdown,
  });

  final String monthLabel;
  final String accountName;
  final int activeCount;
  final double totalSpent;
  final double totalLiters;
  final int totalEntries;
  final double deltaReaisVsLastMonth;
  final List<TeamMember> members;
  final List<TeamAlert> alerts;
  final List<FuelBreakdown> fuelBreakdown;

  double get avgPerEntry => totalEntries == 0 ? 0 : totalSpent / totalEntries;

  /// Members ranked by spend, descending.
  List<TeamMember> get ranking =>
      [...members]..sort((a, b) => b.total.compareTo(a.total));

  @override
  List<Object?> get props => [
        monthLabel,
        totalSpent,
        totalLiters,
        totalEntries,
        members,
        alerts,
        fuelBreakdown,
      ];
}
