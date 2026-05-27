import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/core_providers.dart';
import '../../data/datasources/reports_datasource.dart';
import '../../data/datasources/reports_mock_datasource.dart';
import '../../data/datasources/reports_remote_datasource.dart';
import '../../data/repositories/reports_repository_impl.dart';
import '../../domain/entities/report_data.dart';
import '../../domain/repositories/reports_repository.dart';
import '../../domain/usecases/get_report.dart';

final reportsDataSourceProvider = Provider<ReportsDataSource>((ref) {
  if (AppConfig.useMockData) return ReportsMockDataSource();
  return ReportsRemoteDataSource(ref.watch(apiClientProvider));
});

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryImpl(ref.watch(reportsDataSourceProvider)),
);

final getReportProvider =
    Provider((ref) => GetReport(ref.watch(reportsRepositoryProvider)));

/// `family` arg = isAdmin.
final reportProvider =
    FutureProvider.autoDispose.family<ReportData, bool>((ref, isAdmin) async {
  final result = await ref.watch(getReportProvider).call(isAdmin: isAdmin);
  return result.fold((f) => throw f, (r) => r);
});
