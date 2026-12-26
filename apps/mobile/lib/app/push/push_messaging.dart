import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// null — no Firebase in this build (no google-services.json or
/// GoogleService-Info.plist): no pushes.
/// Overridden in `bootstrap()`.
final pushMessagingProvider = Provider<PushMessaging?>((ref) => null);

/// The only place that touches the Firebase SDK; faked in tests.
class PushMessaging {
  PushMessaging._(this._fcm);

  final FirebaseMessaging _fcm;

  static Future<PushMessaging?> init() async {
    try {
      await Firebase.initializeApp();
      return PushMessaging._(FirebaseMessaging.instance);
    } on Object catch (e) {
      debugPrint('push is off: $e');
      return null;
    }
  }

  /// iOS: the APNs token comes a moment after the start, and without it
  /// `getToken` throws. Not there in 10 s — `tokenRefreshes` brings it later.
  Future<String?> token() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      for (var i = 0; i < 10 && await _fcm.getAPNSToken() == null; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    return _fcm.getToken();
  }

  Stream<String> get tokenRefreshes => _fcm.onTokenRefresh;

  /// The old token dies: the server drops it on the next send.
  Future<void> deleteToken() => _fcm.deleteToken();

  /// iOS and Android 13+ show the system dialog once; later calls do nothing.
  Future<void> requestPermission() => _fcm.requestPermission();

  /// `data` of tapped notifications, first the one that launched the app.
  Stream<Map<String, dynamic>> get taps async* {
    final first = await _fcm.getInitialMessage();
    if (first != null) yield first.data;
    yield* FirebaseMessaging.onMessageOpenedApp.map((m) => m.data);
  }
}
