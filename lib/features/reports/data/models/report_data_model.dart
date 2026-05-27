import '../../../../core/domain/fuel_type.dart';
import '../../domain/entities/report_data.dart';

class ReportDataModel {
  const ReportDataModel({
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
  final int scopeCount;
  final List<Map<String, dynamic>> monthly;
  final List<Map<String, dynamic>> fuelSlices;
  final List<Map<String, dynamic>> topStations;

  factory ReportDataModel.fromJson(Map<String, dynamic> json) =>
      ReportDataModel(
        isAdmin: json['isAdmin'] as bool,
        lastMonthValue: (json['lastMonthValue'] as num).toDouble(),
        total6Months: (json['total6Months'] as num).toDouble(),
        monthlyAvg: (json['monthlyAvg'] as num).toDouble(),
        scopeCount: (json['scopeCount'] as num).toInt(),
        monthly: _list(json['monthly']),
        fuelSlices: _list(json['fuelSlices']),
        topStations: _list(json['topStations']),
      );

  static List<Map<String, dynamic>> _list(dynamic v) => (v as List<dynamic>)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();

  ReportData toEntity() => ReportData(
        isAdmin: isAdmin,
        lastMonthValue: lastMonthValue,
        total6Months: total6Months,
        monthlyAvg: monthlyAvg,
        scopeCount: scopeCount,
        monthly: monthly
            .map((m) => MonthlyPoint(
                  month: m['month'] as String,
                  value: (m['value'] as num).toDouble(),
                ))
            .toList(),
        fuelSlices: fuelSlices
            .map((f) => FuelSlice(
                  fuel: FuelType.fromApi(f['fuel'] as String),
                  value: (f['value'] as num).toDouble(),
                  pct: (f['pct'] as num).toInt(),
                ))
            .toList(),
        topStations: topStations
            .map((s) => StationStat(
                  name: s['name'] as String,
                  visits: (s['visits'] as num).toInt(),
                  value: (s['value'] as num).toDouble(),
                ))
            .toList(),
      );
}
