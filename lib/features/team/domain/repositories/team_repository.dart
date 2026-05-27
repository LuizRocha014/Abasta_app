import '../../../../core/error/result.dart';
import '../entities/member_detail.dart';
import '../entities/team_overview.dart';

abstract interface class TeamRepository {
  Future<Result<TeamOverview>> getOverview();
  Future<Result<MemberDetail>> getMemberDetail(String memberId);
}
