import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/core_providers.dart';
import '../../data/datasources/team_datasource.dart';
import '../../data/datasources/team_mock_datasource.dart';
import '../../data/datasources/team_remote_datasource.dart';
import '../../data/repositories/team_repository_impl.dart';
import '../../domain/entities/member_detail.dart';
import '../../domain/entities/team_overview.dart';
import '../../domain/repositories/team_repository.dart';
import '../../domain/usecases/team_usecases.dart';

final teamDataSourceProvider = Provider<TeamDataSource>((ref) {
  if (AppConfig.useMockData) return TeamMockDataSource();
  return TeamRemoteDataSource(ref.watch(apiClientProvider));
});

final teamRepositoryProvider = Provider<TeamRepository>(
  (ref) => TeamRepositoryImpl(ref.watch(teamDataSourceProvider)),
);

final getTeamOverviewProvider =
    Provider((ref) => GetTeamOverview(ref.watch(teamRepositoryProvider)));
final getMemberDetailProvider =
    Provider((ref) => GetMemberDetail(ref.watch(teamRepositoryProvider)));

final teamOverviewProvider = FutureProvider.autoDispose<TeamOverview>((ref) async {
  final result = await ref.watch(getTeamOverviewProvider).call();
  return result.fold((f) => throw f, (o) => o);
});

final memberDetailProvider =
    FutureProvider.autoDispose.family<MemberDetail, String>((ref, id) async {
  final result = await ref.watch(getMemberDetailProvider).call(id);
  return result.fold((f) => throw f, (d) => d);
});
