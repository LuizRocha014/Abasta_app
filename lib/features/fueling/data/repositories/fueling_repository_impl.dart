import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/collaborator_dashboard.dart';
import '../../domain/entities/fuel_entry.dart';
import '../../domain/entities/new_fuel_entry.dart';
import '../../domain/repositories/fueling_repository.dart';
import '../datasources/fueling_datasource.dart';

class FuelingRepositoryImpl implements FuelingRepository {
  FuelingRepositoryImpl(this._dataSource);

  final FuelingDataSource _dataSource;

  @override
  Future<Result<CollaboratorDashboard>> getDashboard() =>
      _guard(() async => (await _dataSource.getDashboard()).toEntity());

  @override
  Future<Result<List<FuelEntry>>> getEntries({bool teamScope = false}) =>
      _guard(() async => (await _dataSource.getEntries(teamScope: teamScope))
          .map((m) => m.toEntity())
          .toList());

  @override
  Future<Result<FuelEntry>> createEntry(NewFuelEntry draft) =>
      _guard(() async =>
          (await _dataSource.createEntry(draft.toJson())).toEntity());

  /// Runs [body], converting datasource exceptions into [Failure]s.
  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Ok(await body());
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
