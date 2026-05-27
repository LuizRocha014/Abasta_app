import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/member_detail.dart';
import '../../domain/entities/team_overview.dart';
import '../../domain/repositories/team_repository.dart';
import '../datasources/team_datasource.dart';

class TeamRepositoryImpl implements TeamRepository {
  TeamRepositoryImpl(this._dataSource);

  final TeamDataSource _dataSource;

  @override
  Future<Result<TeamOverview>> getOverview() =>
      _guard(() async => (await _dataSource.getOverview()).toEntity());

  @override
  Future<Result<MemberDetail>> getMemberDetail(String memberId) =>
      _guard(() async {
        final result = await _dataSource.getMemberDetail(memberId);
        return MemberDetail(
          member: result.member.toEntity(),
          entries: result.entries.map((m) => m.toEntity()).toList(),
        );
      });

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
