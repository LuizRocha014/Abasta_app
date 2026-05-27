import '../../../../core/error/result.dart';
import '../entities/report_data.dart';
import '../repositories/reports_repository.dart';

class GetReport {
  const GetReport(this._repo);
  final ReportsRepository _repo;
  Future<Result<ReportData>> call({required bool isAdmin}) =>
      _repo.getReport(isAdmin: isAdmin);
}
