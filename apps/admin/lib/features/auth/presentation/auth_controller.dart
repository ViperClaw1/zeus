import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/auth/data/auth_repository.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_core/zeus_core.dart';

/// Login actions. State is only "busy or not"; each action returns its
/// [AppFailure] (`null` = success) so the error stays on its screen.
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<AppFailure?> requestOtp(String phone) =>
      _run(() => _repo.requestOtp(phone));

  Future<AppFailure?> verify(String phone, String code) => _run(() async {
    final role = await _repo.verify(phone, code);
    ref.read(sessionProvider.notifier).state = role;
  });

  Future<void> logout() async {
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
