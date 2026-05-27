import '../../../../core/error/result.dart';
import '../entities/collaborator_dashboard.dart';
import '../entities/fuel_entry.dart';
import '../entities/new_fuel_entry.dart';
import '../repositories/fueling_repository.dart';

class GetCollaboratorDashboard {
  const GetCollaboratorDashboard(this._repo);
  final FuelingRepository _repo;
  Future<Result<CollaboratorDashboard>> call() => _repo.getDashboard();
}

class GetFuelEntries {
  const GetFuelEntries(this._repo);
  final FuelingRepository _repo;
  Future<Result<List<FuelEntry>>> call({bool teamScope = false}) =>
      _repo.getEntries(teamScope: teamScope);
}

class CreateFuelEntry {
  const CreateFuelEntry(this._repo);
  final FuelingRepository _repo;
  Future<Result<FuelEntry>> call(NewFuelEntry draft) => _repo.createEntry(draft);
}
