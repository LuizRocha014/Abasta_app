import '../../../core/error/result.dart';

/// Opção de tipo de combustível para os formulários (id + rótulo).
class FuelTypeOption {
  const FuelTypeOption({required this.id, required this.label});
  final int id;
  final String label;
}

/// Dados da empresa para pré-preencher o formulário de edição.
class CompanyInfo {
  const CompanyInfo({
    required this.name,
    this.legalName,
    this.cnpj,
    this.monthlyBudget,
  });
  final String name;
  final String? legalName;
  final String? cnpj;
  final double? monthlyBudget;
}

/// Item genérico de uma lista de cadastro (id + título + subtítulo + dados crus).
class RegItem {
  const RegItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.extra = const {},
  });
  final String id;
  final String title;
  final String? subtitle;

  /// Campos crus extras (para pré-preencher a edição).
  final Map<String, dynamic> extra;
}

/// Contrato dos cadastros do gestor (CRUD de colaborador, veículo, posto, conta,
/// convite e empresa). Implementado na camada de dados sobre a API.
abstract interface class RegistrationRepository {
  // ---- Criação ----
  Future<Result<void>> createCollaborator({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String? jobTitle,
    String? phone,
  });

  Future<Result<void>> createVehicle({
    required String plate,
    String? label,
    String? make,
    String? model,
    int? defaultFuelTypeId,
  });

  Future<Result<void>> createStation({
    required String name,
    String? brand,
    String? city,
    String? state,
  });

  Future<Result<void>> createFuelAccount({
    required String distributor,
    String? accountNumber,
  });

  Future<Result<String>> createInvitation({
    required String email,
    required String role,
  });

  Future<Result<void>> updateCompany({
    required String name,
    String? legalName,
    String? cnpj,
    double? monthlyBudget,
  });

  // ---- Edição ----
  Future<Result<void>> updateVehicle({
    required String id,
    required String plate,
    String? label,
    String? make,
    String? model,
    int? defaultFuelTypeId,
  });

  Future<Result<void>> updateStation({
    required String id,
    required String name,
    String? brand,
    String? city,
    String? state,
  });

  Future<Result<void>> updateFuelAccount({
    required String id,
    required String distributor,
    String? accountNumber,
  });

  // ---- Exclusão (desativação) ----
  Future<Result<void>> deleteVehicle(String id);
  Future<Result<void>> deleteStation(String id);
  Future<Result<void>> deleteFuelAccount(String id);
  Future<Result<void>> deleteCollaborator(String id);

  // ---- Vínculo motorista ↔ veículo ----
  Future<Result<void>> assignDriver({required String vehicleId, required String userId});

  // ---- Listagens ----
  Future<Result<List<RegItem>>> listCollaborators();
  Future<Result<List<RegItem>>> listVehicles();
  Future<Result<List<RegItem>>> listStations();
  Future<Result<List<RegItem>>> listFuelAccounts();

  // ---- Lookups ----
  Future<Result<CompanyInfo>> getCompany();
  Future<Result<List<FuelTypeOption>>> getFuelTypes();
}
