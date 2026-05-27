import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_datasource.dart';

/// Bridges the [AuthDataSource] (mock or remote) to the domain contract,
/// translating exceptions into [Failure]s.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthDataSource _dataSource;

  @override
  Future<Result<AppUser>> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final model = await _dataSource.login(
        email: email,
        password: password,
        role: role.apiValue,
      );
      return Ok(model.toEntity());
    } on AuthException catch (e) {
      return Err(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(UnexpectedFailure());
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _dataSource.logout();
      return const Ok(null);
    } catch (_) {
      // Logout should never block the user from leaving.
      return const Ok(null);
    }
  }
}
