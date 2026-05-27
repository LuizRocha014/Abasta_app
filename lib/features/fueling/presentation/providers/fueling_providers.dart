import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/core_providers.dart';
import '../../data/datasources/fueling_datasource.dart';
import '../../data/datasources/fueling_mock_datasource.dart';
import '../../data/datasources/fueling_remote_datasource.dart';
import '../../data/repositories/fueling_repository_impl.dart';
import '../../domain/entities/collaborator_dashboard.dart';
import '../../domain/entities/fuel_entry.dart';
import '../../domain/repositories/fueling_repository.dart';
import '../../domain/usecases/fueling_usecases.dart';

final fuelingDataSourceProvider = Provider<FuelingDataSource>((ref) {
  if (AppConfig.useMockData) return FuelingMockDataSource();
  return FuelingRemoteDataSource(ref.watch(apiClientProvider));
});

final fuelingRepositoryProvider = Provider<FuelingRepository>(
  (ref) => FuelingRepositoryImpl(ref.watch(fuelingDataSourceProvider)),
);

final getDashboardProvider = Provider(
  (ref) => GetCollaboratorDashboard(ref.watch(fuelingRepositoryProvider)),
);
final getEntriesProvider = Provider(
  (ref) => GetFuelEntries(ref.watch(fuelingRepositoryProvider)),
);
final createEntryProvider = Provider(
  (ref) => CreateFuelEntry(ref.watch(fuelingRepositoryProvider)),
);

/// Collaborator home data.
final dashboardProvider = FutureProvider.autoDispose<CollaboratorDashboard>(
  (ref) async {
    final result = await ref.watch(getDashboardProvider).call();
    return result.fold((f) => throw f, (d) => d);
  },
);

/// Fueling history. `family` arg = teamScope (true for the admin team history).
final entriesProvider =
    FutureProvider.autoDispose.family<List<FuelEntry>, bool>(
  (ref, teamScope) async {
    final result = await ref.watch(getEntriesProvider).call(teamScope: teamScope);
    return result.fold((f) => throw f, (list) => list);
  },
);
