import '../../../../core/network/api_catalog.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../fueling/data/models/fuel_entry_model.dart';
import '../models/team_member_model.dart';
import '../models/team_overview_model.dart';
import 'team_datasource.dart';

/// Modo gestor. A visão da equipe vem pronta de `GET /api/team/overview`
/// (agregada no backend). O detalhe do colaborador compõe perfil + lançamentos.
class TeamRemoteDataSource implements TeamDataSource {
  TeamRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<TeamOverviewModel> getOverview() async {
    final data =
        await _client.get(ApiEndpoints.teamOverview) as Map<String, dynamic>;
    return TeamOverviewModel.fromJson(data);
  }

  @override
  Future<({TeamMemberModel member, List<FuelEntryModel> entries})>
      getMemberDetail(String memberId) async {
    final userJson =
        await _client.get(ApiEndpoints.user(memberId)) as Map<String, dynamic>;
    final entriesJson = (await _client.get(
      ApiEndpoints.fuelEntries,
      query: {'userId': memberId, 'take': 200},
    ) as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final fuelCodeById = await ApiCatalog.fuelTypeCodeById(_client);

    final total = entriesJson.fold<double>(
        0, (s, e) => s + ((e['totalAmount'] as num?)?.toDouble() ?? 0));
    final liters = entriesJson.fold<double>(
        0, (s, e) => s + ((e['liters'] as num?)?.toDouble() ?? 0));

    final member = TeamMemberModel.fromJson({
      'id': userJson['id'],
      'name': (userJson['fullName'] as String?) ?? '',
      'role': (userJson['jobTitle'] as String?) ?? 'Colaborador',
      'vehicle': '',
      'email': (userJson['email'] as String?) ?? '',
      'total': total,
      'liters': liters,
      'entries': entriesJson.length,
      'delta': 0,
    });

    final userNameById = {memberId: member.name};
    final entries = entriesJson
        .map((e) => FuelEntryModel.fromApi(e,
            fuelCodeById: fuelCodeById, userNameById: userNameById))
        .toList();

    return (member: member, entries: entries);
  }
}
