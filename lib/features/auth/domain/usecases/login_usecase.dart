import '../../../../core/error/result.dart';
import '../entities/app_user.dart';
import '../entities/user_role.dart';
import '../repositories/auth_repository.dart';

/// Sign a user in. Thin orchestration over [AuthRepository] — kept as an
/// explicit usecase so the presentation layer never talks to repositories.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AppUser>> call({
    required String email,
    required String password,
    required UserRole role,
  }) {
    return _repository.login(email: email, password: password, role: role);
  }
}
