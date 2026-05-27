import '../../../../core/error/result.dart';
import '../entities/report_data.dart';

abstract interface class ReportsRepository {
  /// [isAdmin] selects the fleet-wide report vs the collaborator's own.
  Future<Result<ReportData>> getReport({required bool isAdmin});
}
