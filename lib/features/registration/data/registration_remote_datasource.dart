import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/registration_repository.dart';

/// Chamadas HTTP dos cadastros do gestor (CRUD).
class RegistrationRemoteDataSource {
  RegistrationRemoteDataSource(this._client);

  final ApiClient _client;

  // ---- Criação ----
  Future<void> createCollaborator(Map<String, dynamic> body) =>
      _client.post(ApiEndpoints.users, body: body);
  Future<void> createVehicle(Map<String, dynamic> body) =>
      _client.post(ApiEndpoints.vehicles, body: body);
  Future<void> createStation(Map<String, dynamic> body) =>
      _client.post(ApiEndpoints.stations, body: body);
  Future<void> createFuelAccount(Map<String, dynamic> body) =>
      _client.post(ApiEndpoints.fuelAccounts, body: body);

  Future<String> createInvitation(Map<String, dynamic> body) async {
    final data = await _client.post(ApiEndpoints.invitations, body: body)
        as Map<String, dynamic>;
    return (data['token'] as String?) ?? '';
  }

  // ---- Edição ----
  Future<void> updateVehicle(String id, Map<String, dynamic> body) =>
      _client.put('${ApiEndpoints.vehicles}/$id', body: body);
  Future<void> updateStation(String id, Map<String, dynamic> body) =>
      _client.put('${ApiEndpoints.stations}/$id', body: body);
  Future<void> updateFuelAccount(String id, Map<String, dynamic> body) =>
      _client.put('${ApiEndpoints.fuelAccounts}/$id', body: body);
  Future<void> updateCompany(Map<String, dynamic> body) =>
      _client.put(ApiEndpoints.company, body: body);

  // ---- Exclusão ----
  Future<void> deleteVehicle(String id) =>
      _client.delete('${ApiEndpoints.vehicles}/$id');
  Future<void> deleteStation(String id) =>
      _client.delete('${ApiEndpoints.stations}/$id');
  Future<void> deleteFuelAccount(String id) =>
      _client.delete('${ApiEndpoints.fuelAccounts}/$id');
  Future<void> deleteCollaborator(String id) =>
      _client.delete('${ApiEndpoints.users}/$id');

  // ---- Vínculo ----
  Future<void> assignDriver(String vehicleId, String userId) =>
      _client.post(ApiEndpoints.assignDriver(vehicleId), body: {'userId': userId});

  // ---- Listagens ----
  Future<List<RegItem>> listCollaborators() async {
    final data = (await _client.get(ApiEndpoints.users) as List<dynamic>)
        .cast<Map<String, dynamic>>();
    return data
        .map((u) => RegItem(
              id: u['id'] as String,
              title: (u['fullName'] as String?) ?? '',
              subtitle:
                  '${u['role'] == 'admin' ? 'Gestor' : 'Colaborador'} · ${u['email'] ?? ''}',
              extra: u,
            ))
        .toList();
  }

  Future<List<RegItem>> listVehicles() async {
    final data = (await _client.get(ApiEndpoints.vehicles, query: {'take': 200})
            as List<dynamic>)
        .cast<Map<String, dynamic>>();
    return data
        .map((v) => RegItem(
              id: v['id'] as String,
              title: (v['plate'] as String?) ?? '',
              subtitle: (v['label'] as String?) ??
                  [v['make'], v['model']].whereType<String>().join(' '),
              extra: v,
            ))
        .toList();
  }

  Future<List<RegItem>> listStations() async {
    final data =
        (await _client.get(ApiEndpoints.stations) as List<dynamic>)
            .cast<Map<String, dynamic>>();
    return data
        .map((s) => RegItem(
              id: s['id'] as String,
              title: (s['name'] as String?) ?? '',
              subtitle: [s['brand'], s['city']].whereType<String>().join(' · '),
              extra: s,
            ))
        .toList();
  }

  Future<List<RegItem>> listFuelAccounts() async {
    final data =
        (await _client.get(ApiEndpoints.fuelAccounts) as List<dynamic>)
            .cast<Map<String, dynamic>>();
    return data
        .map((a) => RegItem(
              id: a['id'] as String,
              title: (a['distributor'] as String?) ?? '',
              subtitle: a['accountNumber'] as String?,
              extra: a,
            ))
        .toList();
  }

  // ---- Lookups ----
  Future<CompanyInfo> getCompany() async {
    final data = await _client.get(ApiEndpoints.company) as Map<String, dynamic>;
    return CompanyInfo(
      name: (data['name'] as String?) ?? '',
      legalName: data['legalName'] as String?,
      cnpj: data['cnpj'] as String?,
      monthlyBudget: (data['monthlyBudget'] as num?)?.toDouble(),
    );
  }

  Future<List<FuelTypeOption>> getFuelTypes() async {
    final data = await _client.get(ApiEndpoints.fuelTypes) as List<dynamic>;
    return data
        .cast<Map<String, dynamic>>()
        .map((e) => FuelTypeOption(
              id: (e['id'] as num).toInt(),
              label: (e['label'] as String?) ?? (e['code'] as String? ?? ''),
            ))
        .toList();
  }
}
