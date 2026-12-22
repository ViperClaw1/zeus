import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

/// `/v1/ws/support/{ticketId}` while the chat is open (spec support-chat);
/// null signed out. The support controller starts it.
final AutoDisposeProviderFamily<RealtimeSocket?, String> supportSocketProvider =
    Provider.autoDispose.family<RealtimeSocket?, String>((ref, id) {
      if (ref.watch(sessionProvider) == null) return null;
      final socket = RealtimeSocket(
        url: wsUrl(ref.watch(appConfigProvider).apiBaseUrl, '/ws/support/$id'),
        token: ref.watch(authInterceptorProvider).freshAccessToken,
      );
      ref.onDispose(() => unawaited(socket.dispose()));
      return socket;
    });
