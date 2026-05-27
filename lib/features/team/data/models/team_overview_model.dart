import '../../../../core/domain/fuel_type.dart';
import '../../domain/entities/team_overview.dart';
import 'team_member_model.dart';

class TeamOverviewModel {
  const TeamOverviewModel({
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
  final List<TeamMemberModel> members;
  final List<Map<String, dynamic>> alerts;
  final List<Map<String, dynamic>> fuelBreakdown;

  factory TeamOverviewModel.fromJson(Map<String, dynamic> json) =>
      TeamOverviewModel(
        monthLabel: json['monthLabel'] as String,
        accountName: json['accountName'] as String,
        activeCount: (json['activeCount'] as num).toInt(),
        totalSpent: (json['totalSpent'] as num).toDouble(),
        totalLiters: (json['totalLiters'] as num).toDouble(),
        totalEntries: (json['totalEntries'] as num).toInt(),
        deltaReaisVsLastMonth:
            (json['deltaReaisVsLastMonth'] as num).toDouble(),
        members: (json['members'] as List<dynamic>)
            .map((e) => TeamMemberModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        alerts: (json['alerts'] as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        fuelBreakdown: (json['fuelBreakdown'] as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
      );

  TeamOverview toEntity() => TeamOverview(
        monthLabel: monthLabel,
        accountName: accountName,
        activeCount: activeCount,
        totalSpent: totalSpent,
        totalLiters: totalLiters,
        totalEntries: totalEntries,
        deltaReaisVsLastMonth: deltaReaisVsLastMonth,
        members: members.map((m) => m.toEntity()).toList(),
        alerts: alerts
            .map((a) => TeamAlert(
                  severity: AlertSeverity.values.byName(a['severity'] as String),
                  title: a['title'] as String,
                  subtitle: a['subtitle'] as String,
                ))
            .toList(),
        fuelBreakdown: fuelBreakdown
            .map((f) => FuelBreakdown(
                  fuel: FuelType.fromApi(f['fuel'] as String),
                  value: (f['value'] as num).toDouble(),
                ))
            .toList(),
      );
}
