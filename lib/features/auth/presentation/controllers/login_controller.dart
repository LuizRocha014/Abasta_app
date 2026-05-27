import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user_role.dart';
import '../providers/auth_providers.dart';
import 'session_controller.dart';

class LoginState {
  const LoginState({this.loading = false, this.error});

  final bool loading;
  final String? error;

  LoginState copyWith({bool? loading, String? error, bool clearError = false}) {
    return LoginState(
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Drives the login form: runs the usecase, surfaces errors, and on success
/// populates the session (which makes the router redirect to the right home).
class LoginController extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<void> submit({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    state = state.copyWith(loading: true, clearError: true);

    final result = await ref.read(loginUseCaseProvider).call(
          email: email,
          password: password,
          role: role,
        );

    result.fold(
      (failure) => state = state.copyWith(loading: false, error: failure.message),
      (user) {
        state = state.copyWith(loading: false);
        ref.read(sessionControllerProvider.notifier).signIn(user);
      },
    );
  }
}

final loginControllerProvider =
    NotifierProvider<LoginController, LoginState>(LoginController.new);
