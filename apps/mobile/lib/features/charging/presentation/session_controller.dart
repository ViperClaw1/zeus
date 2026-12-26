import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/session_socket.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';

final AutoDisposeAsyncNotifierProviderFamily<
  SessionController,
  ChargingSession,
  String
>
sessionProvider = AsyncNotifierProvider.autoDispose
    .family<SessionController, ChargingSession, String>(SessionController.new);

/// The charging screen's session (spec charging-session): `GET
/// /sessions/{id}`, then `session.update` from WS `/v1/ws/sessions/{id}` —
/// the whole session, it replaces the state. Every socket (re)connect and
/// every return from the background re-reads the REST snapshot: events missed
/// without the socket are not replayed (ADR-0012). Once the session is final
/// the socket closes.
class SessionController
    extends AutoDisposeFamilyAsyncNotifier<ChargingSession, String> {
  RealtimeSocket? _socket;

  @override
  Future<ChargingSession> build(String id) async {
    final socket = _socket = ref.watch(sessionSocketProvider(id));
    if (socket != null) {
      final subs = [
        socket.events.listen(_onEvent),
        socket.ready.listen((_) => unawaited(refresh())),
      ];
      // Closed in the background, reopened on resume (then `ready` reloads).
      final lifecycle = AppLifecycleListener(
        onPause: socket.stop,
        onResume: () {
          if (state.valueOrNull?.active ?? false) socket.start();
        },
      );
      ref.onDispose(() {
        lifecycle.dispose();
        for (final sub in subs) {
          unawaited(sub.cancel());
        }
      });
    }
    final first = await ref.read(sessionsRepositoryProvider).get(id);
    if (first.active) socket?.start();
    return first;
  }

  void _onEvent(Map<String, dynamic> msg) {
    if (msg['type'] != 'session.update') return;
    final ChargingSession s;
    try {
      s = sessionFromJson(msg['session']);
    } on Object {
      return; // a malformed event must not break the screen
    }
    if (s.id == arg) _set(s);
  }

  void _set(ChargingSession s) {
    state = AsyncData(s);
    if (!s.active) _socket?.stop(); // final: nothing changes now
  }

  /// Reads the snapshot again; an error keeps the last one.
  Future<void> refresh() async {
    try {
      _set(await ref.read(sessionsRepositoryProvider).get(arg));
    } on AppFailure {
      // Keep the last snapshot; the next reconnect tries again.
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
    await refresh();
    return state.valueOrNull?.active == false ? null : failure;
  }
}
