import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/push/push_controller.dart';
import 'package:zeus_mobile/features/auth/data/auth_repository.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

/// Login actions. State is only "busy or not"; each action returns its
/// [AppFailure] (`null` = success) so an error stays on the screen that
/// caused it instead of leaking to the other login screen.
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<AppFailure?> requestOtp(String phone, String language) =>
      _run(() => _repo.requestOtp(phone, language));

  Future<AppFailure?> verify(String phone, String code) => _run(() async {
    final role = await _repo.verify(phone, code);
    ref.read(sessionProvider.notifier).state = role;
  });

  Future<void> logout() async {
    await ref.read(pushControllerProvider).unregister();
    await _repo.logout();
    ref.read(sessionProvider.notifier).state = null;
  }

  Future<AppFailure?> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      return null;
    } on AppFailure catch (f) {
      return f;
    } finally {
      state = const AsyncData(null);
    }
  }
}
