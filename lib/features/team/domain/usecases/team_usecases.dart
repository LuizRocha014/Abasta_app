import '../../../../core/error/result.dart';
import '../entities/member_detail.dart';
import '../entities/team_overview.dart';
import '../repositories/team_repository.dart';

class GetTeamOverview {
  const GetTeamOverview(this._repo);
  final TeamRepository _repo;
  Future<Result<TeamOverview>> call() => _repo.getOverview();
}

class GetMemberDetail {
  const GetMemberDetail(this._repo);
  final TeamRepository _repo;
  Future<Result<MemberDetail>> call(String id) => _repo.getMemberDetail(id);
}
