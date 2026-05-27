import '../../../../core/config/app_config.dart';
import '../../../../core/mock/abasta_seed.dart';
import '../../../fueling/data/models/fuel_entry_model.dart';
import '../models/team_member_model.dart';
import '../models/team_overview_model.dart';
import 'team_datasource.dart';

/// Builds the manager overview and member drill-ins from [AbastaSeed].
class TeamMockDataSource implements TeamDataSource {
  @override
  Future<TeamOverviewModel> getOverview() async {
    await Future<void>.delayed(AppConfig.mockLatency);

    final totalSpent =
        AbastaSeed.users.fold<double>(0, (s, u) => s + (u['total'] as num));
    final totalLiters =
        AbastaSeed.users.fold<double>(0, (s, u) => s + (u['liters'] as num));
    final totalEntries =
        AbastaSeed.users.fold<int>(0, (s, u) => s + (u['entries'] as int));

    return TeamOverviewModel.fromJson({
      'monthLabel': 'Equipe · maio',
      'accountName': 'BR Distribuidora',
      'activeCount': AbastaSeed.users.length,
      'totalSpent': totalSpent,
      'totalLiters': totalLiters,
      'totalEntries': totalEntries,
      'deltaReaisVsLastMonth': 1142,
      'members': AbastaSeed.users,
      'alerts': const [
        {
          'severity': 'danger',
          'title': 'Carlos Lima passou o limite',
          'subtitle': r'R$ 2.540 · 18% acima do orçamento mensal',
        },
        {
          'severity': 'warn',
          'title': '2 notas sem KM',
          'subtitle': 'Pedro Castro · Ana Beatriz',
        },
        {
          'severity': 'success',
          'title': 'Frota -12% no mês',
          'subtitle': 'Boa redução, continue assim.',
        },
      ],
      'fuelBreakdown': AbastaSeed.fuelDistribution,
    });
  }

  @override
  Future<({TeamMemberModel member, List<FuelEntryModel> entries})>
      getMemberDetail(String memberId) async {
    await Future<void>.delayed(AppConfig.mockLatency);

    final userJson = AbastaSeed.users.firstWhere(
      (u) => u['id'] == memberId,
      orElse: () => AbastaSeed.users.first,
    );
    final member = TeamMemberModel.fromJson(userJson);

    final entries = AbastaSeed.entries
        .where((e) => e['userId'] == member.id)
        .map((e) => {...e, 'userName': member.name})
        .map(FuelEntryModel.fromJson)
        .toList();

    return (member: member, entries: entries);
  }
}
