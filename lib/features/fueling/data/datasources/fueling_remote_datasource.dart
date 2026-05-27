import '../../../../core/network/api_catalog.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/collaborator_dashboard_model.dart';
import '../models/fuel_entry_model.dart';
import 'fueling_datasource.dart';

/// Implementação HTTP do fueling. O dashboard vem pronto de `/api/me/dashboard`;
/// o histórico vem de `/api/fuel-entries` (denormalizado no cliente).
class FuelingRemoteDataSource implements FuelingDataSource {
  FuelingRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<List<FuelEntryModel>> getEntries({bool teamScope = false}) async {
    final query = <String, dynamic>{'take': 500};
    if (!teamScope && _client.currentUserId != null) {
      query['userId'] = _client.currentUserId;
    }
    final data = (await _client.get(ApiEndpoints.fuelEntries, query: query)
            as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final fuelCodeById = await ApiCatalog.fuelTypeCodeById(_client);
    final userNameById =
        teamScope ? await ApiCatalog.userNamesById(_client) : <String, String>{};

    return data
        .map((e) => FuelEntryModel.fromApi(e,
            fuelCodeById: fuelCodeById, userNameById: userNameById))
        .toList();
  }

  @override
  Future<CollaboratorDashboardModel> getDashboard() async {
    final data =
        await _client.get(ApiEndpoints.meDashboard) as Map<String, dynamic>;
    return CollaboratorDashboardModel.fromJson(data);
  }

  @override
  Future<FuelEntryModel> createEntry(Map<String, dynamic> body) async {
    final me = _client.currentUserId;
    final fuelIdByCode = await ApiCatalog.fuelTypeIdByCode(_client);

    // Veículo do motorista logado; se não houver vínculo, cai no 1º da empresa.
    final vehicleId = await _myVehicleId();

    final created = await _client.post(ApiEndpoints.fuelEntries, body: {
      'userId': me,
      'vehicleId': vehicleId,
      'fuelTypeId': fuelIdByCode[body['fuel']],
      'stationName': body['station'],
      'liters': body['liters'],
      'pricePerLiter': body['pricePerLiter'],
      'totalAmount': body['total'],
      'odometerKm': body['km'],
      'fueledAt': DateTime.now().toUtc().toIso8601String(),
      'source': 'manual',
    }) as Map<String, dynamic>;

    final fuelCodeById = await ApiCatalog.fuelTypeCodeById(_client);
    return FuelEntryModel.fromApi(created,
        fuelCodeById: fuelCodeById, userNameById: const {});
  }

  Future<dynamic> _myVehicleId() async {
    try {
      final mine =
          await _client.get(ApiEndpoints.myVehicle) as Map<String, dynamic>;
      return mine['id'];
    } catch (_) {
      // Sem veículo vinculado — usa o primeiro da empresa como fallback.
      final vehicles = (await _client
          .get(ApiEndpoints.vehicles, query: {'take': 1}) as List<dynamic>)
          .cast<Map<String, dynamic>>();
      return vehicles.isNotEmpty ? vehicles.first['id'] : null;
    }
  }
}
