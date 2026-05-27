import '../models/app_user_model.dart';

/// Datasource contract for authentication. Implemented twice: an in-memory mock
/// and an HTTP-backed remote. The repository depends only on this interface.
abstract interface class AuthDataSource {
  /// Returns the authenticated user (and, in the remote impl, stores the token
  /// on the shared [ApiClient]).
  Future<AppUserModel> login({
    required String email,
    required String password,
    required String role,
  });

  Future<void> logout();
}
