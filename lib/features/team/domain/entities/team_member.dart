import 'package:equatable/equatable.dart';

/// A collaborator as seen by the manager, with their monthly aggregates.
class TeamMember extends Equatable {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.vehicle,
    required this.email,
    required this.total,
    required this.liters,
    required this.entries,
    required this.deltaPct,
  });

  final String id;
  final String name;
  final String role;
  final String vehicle;
  final String email;
  final double total;
  final double liters;
  final int entries;

  /// Variation vs last month, in percent (positive = spent more).
  final int deltaPct;

  double get avgPerEntry => entries == 0 ? 0 : total / entries;
  double get avgPricePerLiter => liters == 0 ? 0 : total / liters;

  /// Rough consumption estimate shown on the detail screen.
  double get estConsumption => entries == 0 ? 0 : liters / entries * 0.7;

  @override
  List<Object?> get props => [id];
}
