import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';

final AutoDisposeAsyncNotifierProviderFamily<
  SessionController,
  ChargingSession,
  String
>
sessionProvider = AsyncNotifierProvider.autoDispose
    .family<SessionController, ChargingSession, String>(SessionController.new);

/// The charging screen's session: `GET /sessions/{id}`, then a refresh every
/// [pollEvery] while it is active.
// ponytail: REST polling for the PR 11 skeleton; WS `/ws/sessions/{id}`
// replaces the timer in Н6 (charging-session.md).
class SessionController
    extends AutoDisposeFamilyAsyncNotifier<ChargingSession, String> {
  static const pollEvery = Duration(seconds: 2);

  Timer? _timer;

  @override
  Future<ChargingSession> build(String id) async {
    _timer = Timer.periodic(pollEvery, (_) => unawaited(_poll()));
    ref.onDispose(() => _timer?.cancel());
    return ref.read(sessionsRepositoryProvider).get(id);
  }

  Future<void> _poll() async {
    final s = state.valueOrNull;
    if (s == null) return;
    if (!s.active) return _timer?.cancel(); // final: nothing changes now
    try {
      state = AsyncData(await ref.read(sessionsRepositoryProvider).get(arg));
    } on AppFailure {
      // Keep the last snapshot; the next tick tries again.
    }
  }

  /// «Завершить»: null once the stop is sent or the session has already
  /// ended (409 `session_finished` → the refresh shows the result).
  Future<AppFailure?> stop() async {
    AppFailure? failure;
    try {
      await ref.read(sessionsRepositoryProvider).stop(arg);
    } on AppFailure catch (e) {
      failure = e;
    }
    await _poll();
    return state.valueOrNull?.active == false ? null : failure;
  }
}
