import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/abasta_seed.dart';
import '../../domain/entities/user_role.dart';
import '../models/app_user_model.dart';
import 'auth_datasource.dart';

/// Accepts any non-empty credentials and returns a canned user for the picked
/// role: João Silva (collaborator) or Renata Lopes (gestora).
class AuthMockDataSource implements AuthDataSource {
  @override
  Future<AppUserModel> login({
    required String email,
    required String password,
    required String role,
  }) async {
    await Future<void>.delayed(AppConfig.mockLatency);

    if (email.trim().isEmpty || password.isEmpty) {
      throw AuthException();
    }

    final isAdmin = role == UserRole.admin.apiValue;
    if (isAdmin) {
      return AppUserModel(
        id: 'admin-1',
        name: 'Renata Lopes',
        email: email,
        role: UserRole.admin.apiValue,
      );
    }

    // Collaborator → the seeded "me".
    final me = AbastaSeed.users
        .firstWhere((u) => u['id'] == AbastaSeed.currentCollaboratorId);
    return AppUserModel(
      id: me['id'] as String,
      name: me['name'] as String,
      email: email,
      role: UserRole.collaborator.apiValue,
      vehicle: me['vehicle'] as String?,
    );
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(AppConfig.mockLatency);
  }
}
