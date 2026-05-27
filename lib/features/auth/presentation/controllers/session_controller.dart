import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_user.dart';
import '../providers/auth_providers.dart';

/// Holds the currently authenticated user. `null` means signed out — the
/// router watches this to gate the protected routes.
class SessionController extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  void signIn(AppUser user) => state = user;

  Future<void> signOut() async {
    await ref.read(logoutUseCaseProvider).call();
    state = null;
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, AppUser?>(SessionController.new);

/// Convenience: the signed-in user, assumed present on protected screens.
final currentUserProvider = Provider<AppUser>((ref) {
  final user = ref.watch(sessionControllerProvider);
  if (user == null) {
    throw StateError('currentUserProvider read while signed out');
  }
  return user;
});
