import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

/// `/v1/ws/sessions/{id}` for an open charging screen (spec charging-session);
/// null signed out. Not started here: the session controller starts it while
/// the session is active and stops it once final or in the background.
final AutoDisposeProviderFamily<RealtimeSocket?, String> sessionSocketProvider =
    Provider.autoDispose.family<RealtimeSocket?, String>((ref, id) {
      if (ref.watch(sessionProvider) == null) return null;
      final socket = RealtimeSocket(
        url: wsUrl(ref.watch(appConfigProvider).apiBaseUrl, '/ws/sessions/$id'),
        token: ref.watch(authInterceptorProvider).freshAccessToken,
      );
      ref.onDispose(() => unawaited(socket.dispose()));
      return socket;
    });
