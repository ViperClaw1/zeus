import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';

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

  Future<void> start(String connectorId, ChargeLimit limit) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(sessionsRepositoryProvider)
          .start(connectorId: connectorId, limit: limit, idempotencyKey: key),
    );
  }
}
