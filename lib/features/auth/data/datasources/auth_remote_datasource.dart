import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/app_user_model.dart';
import 'auth_datasource.dart';

/// Login real contra `POST /api/auth/login`. Lê o `LoginResponse` da API,
/// guarda o access token e o id do usuário no [ApiClient] (para as próximas
/// chamadas autenticadas) e devolve o usuário de domínio.
class AuthRemoteDataSource implements AuthDataSource {
  AuthRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<AppUserModel> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final data = await _client.post(
      ApiEndpoints.login,
      body: {'email': email, 'password': password},
    ) as Map<String, dynamic>;

    final token = data['accessToken'] as String?;
    if (token != null) _client.setAuthToken(token);
    _client.currentUserId = data['userId'] as String?;

    final fullName = (data['fullName'] as String?) ?? '';
    final displayName = (data['displayName'] as String?) ?? '';

    return AppUserModel(
      id: data['userId'] as String,
      name: fullName.isNotEmpty ? fullName : displayName,
      email: (data['email'] as String?) ?? email,
      role: (data['role'] as String?) ?? role,
    );
  }

  @override
  Future<void> logout() async {
    // A API revoga por refresh token; aqui basta limpar a sessão local.
    _client.clearSession();
  }
}
