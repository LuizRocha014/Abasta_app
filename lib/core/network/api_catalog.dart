import 'api_client.dart';
import 'api_endpoints.dart';

/// Pequenos lookups que os datasources remotos usam para "denormalizar" as
/// respostas da API (que trazem ids) nos modelos que o app espera (que trazem
/// código de combustível e nome do colaborador).
abstract final class ApiCatalog {
  /// id do tipo de combustível -> code ("GASOLINA", "DIESEL_S10", ...).
  static Future<Map<int, String>> fuelTypeCodeById(ApiClient client) async {
    final data = await client.get(ApiEndpoints.fuelTypes) as List<dynamic>;
    return {
      for (final e in data.cast<Map<String, dynamic>>())
        (e['id'] as num).toInt(): e['code'] as String,
    };
  }

  /// code -> id (para enviar abastecimento, que usa fuelTypeId).
  static Future<Map<String, int>> fuelTypeIdByCode(ApiClient client) async {
    final data = await client.get(ApiEndpoints.fuelTypes) as List<dynamic>;
    return {
      for (final e in data.cast<Map<String, dynamic>>())
        e['code'] as String: (e['id'] as num).toInt(),
    };
  }

  /// id do usuário -> nome completo.
  static Future<Map<String, String>> userNamesById(ApiClient client) async {
    final data = await client.get(ApiEndpoints.users) as List<dynamic>;
    return {
      for (final e in data.cast<Map<String, dynamic>>())
        e['id'] as String: (e['fullName'] as String?) ?? '',
    };
  }
}
