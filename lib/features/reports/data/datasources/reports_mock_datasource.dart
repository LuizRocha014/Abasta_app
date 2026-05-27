import '../../../../core/config/app_config.dart';
import '../../../../core/mock/abasta_seed.dart';
import '../models/report_data_model.dart';
import 'reports_datasource.dart';

/// Derives the report from [AbastaSeed]. The collaborator view is the same
/// shape scaled down to one person's footprint.
class ReportsMockDataSource implements ReportsDataSource {
  @override
  Future<ReportDataModel> getReport({required bool isAdmin}) async {
    await Future<void>.delayed(AppConfig.mockLatency);

    final scale = isAdmin ? 1.0 : 0.18;
    final monthly = AbastaSeed.monthly
        .map((m) => {
              'month': m['month'],
              'value': (m['value'] as num) * scale,
            })
        .toList();

    final total = monthly.fold<double>(0, (s, m) => s + (m['value'] as num));
    final last = monthly.last['value'] as double;

    final distTotal = AbastaSeed.fuelDistribution
        .fold<double>(0, (s, f) => s + (f['value'] as num));
    final fuelSlices = AbastaSeed.fuelDistribution
        .map((f) => {
              'fuel': f['fuel'],
              'value': f['value'],
              'pct': (((f['value'] as num) / distTotal) * 100).round(),
            })
        .toList();

    return ReportDataModel.fromJson({
      'isAdmin': isAdmin,
      'lastMonthValue': last,
      'total6Months': total,
      'monthlyAvg': total / 6,
      'scopeCount': isAdmin ? 6 : 1,
      'monthly': monthly,
      'fuelSlices': fuelSlices,
      'topStations': AbastaSeed.topStations,
    });
  }
}
