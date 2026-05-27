import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/report_data_model.dart';
import 'reports_datasource.dart';

/// Relatórios vêm prontos de `GET /api/reports` (agregado no backend).
class ReportsRemoteDataSource implements ReportsDataSource {
  ReportsRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<ReportDataModel> getReport({required bool isAdmin}) async {
    final data = await _client.get(
      ApiEndpoints.reports,
      query: {'scope': isAdmin ? 'team' : 'me'},
    ) as Map<String, dynamic>;
    return ReportDataModel.fromJson(data);
  }
}
