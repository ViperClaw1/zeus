import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/app/realtime/realtime_socket.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

/// `http://host/v1` + `/ws/stations` → `ws://host/v1/ws/stations`.
Uri wsUrl(String apiBaseUrl, String path) {
  final url = Uri.parse('$apiBaseUrl$path');
  return url.replace(scheme: url.scheme == 'https' ? 'wss' : 'ws');
}

/// `/v1/ws/stations` while signed in (any role); null signed out. Closed in
/// the background, reopened on resume (then listeners reload, ADR-0012).
final stationsSocketProvider = Provider<RealtimeSocket?>((ref) {
  if (ref.watch(sessionProvider) == null) return null;
  final socket = RealtimeSocket(
    url: wsUrl(ref.watch(appConfigProvider).apiBaseUrl, '/ws/stations'),
    token: ref.watch(authInterceptorProvider).freshAccessToken,
  )..start();
  final lifecycle = AppLifecycleListener(
    onResume: socket.start,
    onPause: socket.stop,
  );
  ref.onDispose(() {
    lifecycle.dispose();
    unawaited(socket.dispose());
  });
  return socket;
});
