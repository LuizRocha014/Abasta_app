import '../../../fueling/data/models/fuel_entry_model.dart';
import '../models/team_member_model.dart';
import '../models/team_overview_model.dart';

abstract interface class TeamDataSource {
  Future<TeamOverviewModel> getOverview();

  /// Returns the member plus their fueling entries (reusing the fueling model).
  Future<({TeamMemberModel member, List<FuelEntryModel> entries})>
      getMemberDetail(String memberId);
}
