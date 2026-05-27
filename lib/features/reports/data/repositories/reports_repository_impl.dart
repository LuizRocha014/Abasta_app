import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/report_data.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_datasource.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._dataSource);

  final ReportsDataSource _dataSource;

  @override
  Future<Result<ReportData>> getReport({required bool isAdmin}) async {
    try {
      final model = await _dataSource.getReport(isAdmin: isAdmin);
      return Ok(model.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on AuthException catch (e) {
      return Err(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(UnexpectedFailure());
    }
  }
}
