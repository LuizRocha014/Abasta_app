import '../models/report_data_model.dart';

abstract interface class ReportsDataSource {
  Future<ReportDataModel> getReport({required bool isAdmin});
}
