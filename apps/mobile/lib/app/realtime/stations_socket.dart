import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/connection.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

/// `/v1/ws/stations` while signed in (any role); null signed out. Closed in
/// the background, reopened on resume (then listeners reload, ADR-0012).
final stationsSocketProvider = Provider<RealtimeSocket?>((ref) {
  if (ref.watch(sessionProvider) == null) return null;
  final socket = RealtimeSocket(
    url: wsUrl(ref.watch(appConfigProvider).apiBaseUrl, '/ws/stations'),
    token: ref.watch(authInterceptorProvider).freshAccessToken,
  )..start();
  final online = ref.read(onlineProvider.notifier);
  final up = socket.ready.listen((_) => online.reached());
  final down = socket.lost.listen((_) => online.lost());
  reconnectWhenOffline(ref, socket);
  final lifecycle = AppLifecycleListener(
    onResume: socket.start,
    onPause: socket.stop,
  );
  ref.onDispose(() {
    lifecycle.dispose();
    unawaited(up.cancel());
    unawaited(down.cancel());
    unawaited(socket.dispose());
  });
  return socket;
});

/// One request can fail while the socket is still alive: then nothing would
/// take the «offline» banner away. A fresh connect answers it — `ready`, or
/// the usual retries. Not in the background, where the socket is stopped.
void reconnectWhenOffline(Ref ref, RealtimeSocket socket) =>
    ref.listen(onlineProvider, (_, online) {
      if (online || !socket.running) return;
      socket
        ..stop()
        ..start();
    });

/// For a provider that shows a REST snapshot: reads it again on every socket
/// (re)connect — start, back online, back from the background — and on each
/// [event] message. The last value stays on screen meanwhile, and if it fails.
void refreshFromSocket(Ref ref, {String? event}) {
  final socket = ref.watch(stationsSocketProvider);
  if (socket == null) return;
  final subs = [
    socket.ready.listen((_) => ref.invalidateSelf()),
    if (event != null)
      socket.events
          .where((msg) => msg['type'] == event)
          .listen((_) => ref.invalidateSelf()),
  ];
  ref.onDispose(() {
    for (final sub in subs) {
      unawaited(sub.cancel());
    }
  });
}
