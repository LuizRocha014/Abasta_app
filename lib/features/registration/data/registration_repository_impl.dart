import '../../../core/error/exceptions.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/registration_repository.dart';
import 'registration_remote_datasource.dart';

class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl(this._remote);

  final RegistrationRemoteDataSource _remote;

  // ---- Criação ----
  @override
  Future<Result<void>> createCollaborator({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String? jobTitle,
    String? phone,
  }) =>
      _guard(() => _remote.createCollaborator({
            'fullName': fullName,
            'email': email,
            'password': password,
            'role': role,
            'jobTitle': jobTitle,
            'phone': phone,
          }));

  @override
  Future<Result<void>> createVehicle({
    required String plate,
    String? label,
    String? make,
    String? model,
    int? defaultFuelTypeId,
  }) =>
      _guard(() => _remote
          .createVehicle(_vehicleBody(plate, label, make, model, defaultFuelTypeId)));

  @override
  Future<Result<void>> createStation({
    required String name,
    String? brand,
    String? city,
    String? state,
  }) =>
      _guard(() => _remote.createStation(_stationBody(name, brand, city, state)));

  @override
  Future<Result<void>> createFuelAccount({
    required String distributor,
    String? accountNumber,
  }) =>
      _guard(() => _remote.createFuelAccount(
          {'distributor': distributor, 'accountNumber': accountNumber}));

  @override
  Future<Result<String>> createInvitation({
    required String email,
    required String role,
  }) =>
      _guard(() => _remote.createInvitation({'email': email, 'role': role}));

  @override
  Future<Result<void>> updateCompany({
    required String name,
    String? legalName,
    String? cnpj,
    double? monthlyBudget,
  }) =>
      _guard(() => _remote.updateCompany({
            'name': name,
            'legalName': legalName,
            'cnpj': cnpj,
            'monthlyBudget': monthlyBudget,
          }));

  // ---- Edição ----
  @override
  Future<Result<void>> updateVehicle({
    required String id,
    required String plate,
    String? label,
    String? make,
    String? model,
    int? defaultFuelTypeId,
  }) =>
      _guard(() => _remote.updateVehicle(id, {
            ..._vehicleBody(plate, label, make, model, defaultFuelTypeId),
            'isActive': true,
          }));

  @override
  Future<Result<void>> updateStation({
    required String id,
    required String name,
    String? brand,
    String? city,
    String? state,
  }) =>
      _guard(() =>
          _remote.updateStation(id, _stationBody(name, brand, city, state)));

  @override
  Future<Result<void>> updateFuelAccount({
    required String id,
    required String distributor,
    String? accountNumber,
  }) =>
      _guard(() => _remote.updateFuelAccount(
          id, {'distributor': distributor, 'accountNumber': accountNumber}));

  // ---- Exclusão ----
  @override
  Future<Result<void>> deleteVehicle(String id) => _guard(() => _remote.deleteVehicle(id));
  @override
  Future<Result<void>> deleteStation(String id) => _guard(() => _remote.deleteStation(id));
  @override
  Future<Result<void>> deleteFuelAccount(String id) => _guard(() => _remote.deleteFuelAccount(id));
  @override
  Future<Result<void>> deleteCollaborator(String id) => _guard(() => _remote.deleteCollaborator(id));

  // ---- Vínculo ----
  @override
  Future<Result<void>> assignDriver({required String vehicleId, required String userId}) =>
      _guard(() => _remote.assignDriver(vehicleId, userId));

  // ---- Listagens ----
  @override
  Future<Result<List<RegItem>>> listCollaborators() => _guard(_remote.listCollaborators);
  @override
  Future<Result<List<RegItem>>> listVehicles() => _guard(_remote.listVehicles);
  @override
  Future<Result<List<RegItem>>> listStations() => _guard(_remote.listStations);
  @override
  Future<Result<List<RegItem>>> listFuelAccounts() => _guard(_remote.listFuelAccounts);

  // ---- Lookups ----
  @override
  Future<Result<CompanyInfo>> getCompany() => _guard(_remote.getCompany);
  @override
  Future<Result<List<FuelTypeOption>>> getFuelTypes() => _guard(_remote.getFuelTypes);

  // ---- helpers ----
  Map<String, dynamic> _vehicleBody(
          String plate, String? label, String? make, String? model, int? fuelId) =>
      {
        'plate': plate,
        'label': label,
        'make': make,
        'model': model,
        'defaultFuelTypeId': fuelId,
      };

  Map<String, dynamic> _stationBody(
          String name, String? brand, String? city, String? state) =>
      {
        'name': name,
        'brand': brand,
        'city': city,
        'state': state,
      };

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
