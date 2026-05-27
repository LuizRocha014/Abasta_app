import '../../domain/entities/collaborator_dashboard.dart';
import 'fuel_entry_model.dart';

class CollaboratorDashboardModel {
  const CollaboratorDashboardModel({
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

  final String monthLabel;
  final double spent;
  final double budget;
  final double deltaReaisVsLastMonth;
  final double liters;
  final double avgConsumption;
  final int entriesCount;
  final int daysToMonthEnd;
  final List<FuelEntryModel> recentEntries;

  factory CollaboratorDashboardModel.fromJson(Map<String, dynamic> json) =>
      CollaboratorDashboardModel(
        monthLabel: json['monthLabel'] as String,
        spent: (json['spent'] as num).toDouble(),
        budget: (json['budget'] as num).toDouble(),
        deltaReaisVsLastMonth:
            (json['deltaReaisVsLastMonth'] as num).toDouble(),
        liters: (json['liters'] as num).toDouble(),
        avgConsumption: (json['avgConsumption'] as num).toDouble(),
        entriesCount: (json['entriesCount'] as num).toInt(),
        daysToMonthEnd: (json['daysToMonthEnd'] as num).toInt(),
        recentEntries: (json['recentEntries'] as List<dynamic>)
            .map((e) => FuelEntryModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  CollaboratorDashboard toEntity() => CollaboratorDashboard(
        monthLabel: monthLabel,
        spent: spent,
        budget: budget,
        deltaReaisVsLastMonth: deltaReaisVsLastMonth,
        liters: liters,
        avgConsumption: avgConsumption,
        entriesCount: entriesCount,
        daysToMonthEnd: daysToMonthEnd,
        recentEntries: recentEntries.map((e) => e.toEntity()).toList(),
      );
}
