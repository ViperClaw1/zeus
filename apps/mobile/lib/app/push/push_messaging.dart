import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// null — no Firebase in this build (no google-services.json): no pushes.
/// Overridden in `bootstrap()`.
final pushMessagingProvider = Provider<PushMessaging?>((ref) => null);

/// The only place that touches the Firebase SDK; faked in tests.
class PushMessaging {
  PushMessaging._(this._fcm);

  final FirebaseMessaging _fcm;

  static Future<PushMessaging?> init() async {
    // iOS: needs an APNs key and GoogleService-Info.plist (no Apple account yet).
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      await Firebase.initializeApp();
      return PushMessaging._(FirebaseMessaging.instance);
    } on Object catch (e) {
      debugPrint('push is off: $e');
      return null;
    }
  }

  Future<String?> token() => _fcm.getToken();

  Stream<String> get tokenRefreshes => _fcm.onTokenRefresh;

  /// The old token dies: the server drops it on the next send.
  Future<void> deleteToken() => _fcm.deleteToken();

  /// Android 13+ shows the system dialog once; later calls do nothing.
  Future<void> requestPermission() => _fcm.requestPermission();

  /// `data` of tapped notifications, first the one that launched the app.
  Stream<Map<String, dynamic>> get taps async* {
    final first = await _fcm.getInitialMessage();
    if (first != null) yield first.data;
    yield* FirebaseMessaging.onMessageOpenedApp.map((m) => m.data);
  }
}
