import '../../../../core/config/app_config.dart';
import '../../../../core/mock/abasta_seed.dart';
import '../models/collaborator_dashboard_model.dart';
import '../models/fuel_entry_model.dart';
import 'fueling_datasource.dart';

/// In-memory fueling data built from [AbastaSeed]. Joins entries to user names
/// the way the real API response would already include them.
class FuelingMockDataSource implements FuelingDataSource {
  final List<Map<String, dynamic>> _entries =
      AbastaSeed.entries.map((e) => Map<String, dynamic>.from(e)).toList();

  String _nameFor(String userId) => (AbastaSeed.users.firstWhere(
        (u) => u['id'] == userId,
        orElse: () => const {'name': ''},
      )['name'] as String);

  Map<String, dynamic> _withName(Map<String, dynamic> entry) => {
        ...entry,
        'userName': _nameFor(entry['userId'] as String),
      };

  @override
  Future<CollaboratorDashboardModel> getDashboard() async {
    await Future<void>.delayed(AppConfig.mockLatency);
    final mine = _entries
        .where((e) => e['userId'] == AbastaSeed.currentCollaboratorId)
        .toList();
    final recent = mine.take(3).map(_withName).toList();

    return CollaboratorDashboardModel.fromJson({
      'monthLabel': 'Maio · 2026',
      'spent': 1847.30,
      'budget': 3000,
      'deltaReaisVsLastMonth': 256,
      'liters': 312.5,
      'avgConsumption': 14.2,
      'entriesCount': 14,
      'daysToMonthEnd': 6,
      'recentEntries': recent,
    });
  }

  @override
  Future<List<FuelEntryModel>> getEntries({bool teamScope = false}) async {
    await Future<void>.delayed(AppConfig.mockLatency);
    final list = teamScope
        ? _entries
        : _entries
            .where((e) => e['userId'] == AbastaSeed.currentCollaboratorId)
            .toList();
    return list.map(_withName).map(FuelEntryModel.fromJson).toList();
  }

  @override
  Future<FuelEntryModel> createEntry(Map<String, dynamic> body) async {
    await Future<void>.delayed(AppConfig.mockLatency);
    final created = {
      'id': 'e${DateTime.now().millisecondsSinceEpoch}',
      'userId': AbastaSeed.currentCollaboratorId,
      'userName': _nameFor(AbastaSeed.currentCollaboratorId),
      'station': body['station'],
      'fuel': body['fuel'],
      'liters': body['liters'],
      'pricePerLiter': body['pricePerLiter'],
      'total': body['total'],
      'km': body['km'] ?? 0,
      'when': 'agora há pouco',
      'date': 'hoje',
    };
    _entries.insert(0, created);
    return FuelEntryModel.fromJson(created);
  }
}
