import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_core/zeus_core.dart';

/// `/v1/ws/stations` while signed in; null signed out. Every (re)connect
/// makes listeners reload (ADR-0012).
final stationsSocketProvider = Provider<RealtimeSocket?>((ref) {
  if (ref.watch(sessionProvider) == null) return null;
  final socket = RealtimeSocket(
    url: wsUrl(ref.watch(appConfigProvider).apiBaseUrl, '/ws/stations'),
    token: ref.watch(authInterceptorProvider).freshAccessToken,
  )..start();
  ref.onDispose(() => unawaited(socket.dispose()));
  return socket;
});
