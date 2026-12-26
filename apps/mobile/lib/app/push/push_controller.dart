import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/app/push/push_messaging.dart';
import 'package:zeus_mobile/app/router.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

final pushDevicesProvider = Provider<PushDevices>(
  (ref) => PushDevices(ref.watch(zeusApiProvider).getUsersApi()),
);

/// `PUT /me/devices`, `DELETE /me/devices/{token}`.
class PushDevices {
  PushDevices(this._api);

  final api.UsersApi _api;

  Future<void> register(String token) => _api.registerDevice(
    deviceRegistration: api.DeviceRegistration(
      token: token,
      platform: defaultTargetPlatform == TargetPlatform.iOS
          ? api.DeviceRegistrationPlatformEnum.ios
          : api.DeviceRegistrationPlatformEnum.android,
    ),
  );

  Future<void> unregister(String token) => _api.unregisterDevice(token: token);
}

/// Watched by `ZeusApp`: lives as long as the app.
final pushControllerProvider = Provider<PushController>((ref) {
  final controller = PushController(ref, ref.watch(pushMessagingProvider));
  ref.onDispose(controller._dispose);
  return controller.._start();
});

/// Keeps the FCM token of this phone on the server while someone is signed in
/// and opens the screen a notification is about (spec notifications).
/// Pushes are an extra: no failure here ever reaches the user.
class PushController {
  PushController(this._ref, this._messaging);

  final Ref _ref;
  final PushMessaging? _messaging;
  final _subscriptions = <StreamSubscription<void>>[];

  /// One at a time: a fast sign-out and sign-in must not swap places.
  Future<void> _queue = Future.value();

  void _start() {
    final messaging = _messaging;
    if (messaging == null) return;
    _ref.listen<Role?>(sessionProvider, (before, role) {
      if (role != null) {
        _enqueue(_register);
        // A partner never starts a charge. The system asks only once.
        if (role == Role.partner) askPermission();
      } else if (before != null) {
        // Also covers an expired session, where DELETE would get 401.
        _enqueue(messaging.deleteToken);
      }
    }, fireImmediately: true);
    _subscriptions
      ..add(messaging.tokenRefreshes.listen((_) => _enqueue(_register)))
      ..add(messaging.taps.listen(_open, onError: _log));
  }

  Future<void> _register() async {
    if (_ref.read(sessionProvider) == null) return;
    final token = await _messaging!.token();
    if (token != null) await _ref.read(pushDevicesProvider).register(token);
  }

  /// Before the sign-out, while the access token still works. Never holds it
  /// up for long: offline, the token is deleted on the phone instead.
  Future<void> unregister() async {
    final messaging = _messaging;
    if (messaging == null) return;
    try {
      await () async {
        final token = await messaging.token();
        if (token != null) {
          await _ref.read(pushDevicesProvider).unregister(token);
        }
      }().timeout(const Duration(seconds: 3));
    } on Object catch (e) {
      _log(e);
    }
  }

  /// Asked on the first charge, when it is clear what the pushes are for;
  /// a partner — on entering the partner mode.
  void askPermission() {
    if (_messaging case final m?) _enqueue(m.requestPermission);
  }

  void _open(Map<String, dynamic> data) {
    final role = _ref.read(sessionProvider);
    final router = _ref.read(routerProvider);
    if (data['type'] == 'support_reply') {
      // One open ticket per user: the chat screen loads it by itself.
      if (role == Role.client || role == Role.partner) {
        router.go('/${role!.name}/support');
      }
      return;
    }
    if (data['type'] == 'payment_failed') {
      if (role == Role.client) router.go('/client/profile/wallet');
      return;
    }
    if (data['stationId'] case final String id when role == Role.partner) {
      router.go('/partner/stations/${Uri.encodeComponent(id)}');
    }
    if (data['sessionId'] case final String id when role == Role.client) {
      router.go('/client/session/${Uri.encodeComponent(id)}');
    }
  }

  void _enqueue(Future<void> Function() action) =>
      _queue = _queue.then((_) => action()).catchError(_log);

  void _log(Object e) => debugPrint('push: ${e.runtimeType}');

  void _dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
  }
}
