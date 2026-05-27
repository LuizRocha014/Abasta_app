import '../../../../core/error/result.dart';
import '../entities/app_user.dart';
import '../entities/user_role.dart';

/// Contract the presentation layer depends on. Implemented in the data layer.
abstract interface class AuthRepository {
  /// Authenticate and return the signed-in user.
  ///
  /// [role] is the mode the user picked on the login screen; the real backend
  /// would derive it from the account, but the contract carries it so the mock
  /// can honour the selection.
  Future<Result<AppUser>> login({
    required String email,
    required String password,
    required UserRole role,
  });

  Future<Result<void>> logout();
}
