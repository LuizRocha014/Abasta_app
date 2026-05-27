import '../models/collaborator_dashboard_model.dart';
import '../models/fuel_entry_model.dart';

abstract interface class FuelingDataSource {
  Future<CollaboratorDashboardModel> getDashboard();
  Future<List<FuelEntryModel>> getEntries({bool teamScope = false});
  Future<FuelEntryModel> createEntry(Map<String, dynamic> body);
}
