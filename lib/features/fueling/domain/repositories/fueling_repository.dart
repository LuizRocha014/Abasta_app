import '../../../../core/error/result.dart';
import '../entities/collaborator_dashboard.dart';
import '../entities/fuel_entry.dart';
import '../entities/new_fuel_entry.dart';

abstract interface class FuelingRepository {
  /// Home payload for the signed-in collaborator.
  Future<Result<CollaboratorDashboard>> getDashboard();

  /// Fueling history. When [teamScope] is true returns the whole team's
  /// entries (admin "Histórico da equipe"); otherwise only the user's own.
  Future<Result<List<FuelEntry>>> getEntries({bool teamScope = false});

  /// Persist a new fueling and return the created entry.
  Future<Result<FuelEntry>> createEntry(NewFuelEntry draft);
}
