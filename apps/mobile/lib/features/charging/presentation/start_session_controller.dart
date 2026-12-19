import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';

/// Charging stops with 100 ₸ left on the balance (tiyn).
const reserveTiyn = 10000;

/// The smallest amount the API accepts: 100 ₸.
const minAmountTiyn = 10000;

final startSessionProvider =
    AutoDisposeAsyncNotifierProvider<StartSessionController, String?>(
      StartSessionController.new,
    );

/// «Начать зарядку»: data is the new session id, null before the first tap.
/// One `Idempotency-Key` per open screen, reused by every retry, so a
/// repeated tap or a retry after a timeout never starts a second session.
class StartSessionController extends AutoDisposeAsyncNotifier<String?> {
  final String key = uuidV4();

  /// Synchronous: the screen opens idle, not loading.
  @override
  FutureOr<String?> build() => null;

  /// [spendable] reads the wallet right before the start: all but the
  /// reserve may be spent.
  Future<void> start(
    String connectorId,
    Future<int> Function() spendable,
  ) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final repository = ref.read(sessionsRepositoryProvider);
    state = await AsyncValue.guard(() async {
      final amount = await spendable() - reserveTiyn;
      if (amount < minAmountTiyn) throw const InsufficientFundsFailure();
      return repository.start(
        connectorId: connectorId,
        amount: amount,
        idempotencyKey: key,
      );
    });
  }
}
