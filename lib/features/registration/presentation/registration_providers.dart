import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/registration_remote_datasource.dart';
import '../data/registration_repository_impl.dart';
import '../domain/registration_repository.dart';

/// Cadastros são uma operação online do gestor — sempre via API.
final registrationRepositoryProvider = Provider<RegistrationRepository>((ref) {
  final client = ref.watch(apiClientProvider);
  return RegistrationRepositoryImpl(RegistrationRemoteDataSource(client));
});

/// Tipos de cadastro com listagem.
enum CadastroType { colaboradores, veiculos, postos, contas }

/// Lista de itens de um tipo de cadastro (recarrega ao invalidar).
final cadastroListProvider = FutureProvider.autoDispose
    .family<List<RegItem>, CadastroType>((ref, type) async {
  final repo = ref.watch(registrationRepositoryProvider);
  final result = await switch (type) {
    CadastroType.colaboradores => repo.listCollaborators(),
    CadastroType.veiculos => repo.listVehicles(),
    CadastroType.postos => repo.listStations(),
    CadastroType.contas => repo.listFuelAccounts(),
  };
  return result.fold((f) => throw f, (list) => list);
});

/// Tipos de combustível para o dropdown do formulário de veículo.
final fuelTypeOptionsProvider =
    FutureProvider.autoDispose<List<FuelTypeOption>>((ref) async {
  final result = await ref.watch(registrationRepositoryProvider).getFuelTypes();
  return result.fold((f) => throw f, (list) => list);
});

/// Dados atuais da empresa para pré-preencher o formulário de edição.
final companyInfoProvider = FutureProvider.autoDispose<CompanyInfo>((ref) async {
  final result = await ref.watch(registrationRepositoryProvider).getCompany();
  return result.fold((f) => throw f, (c) => c);
});
