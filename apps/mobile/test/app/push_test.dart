import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/push/push_controller.dart';
import 'package:zeus_mobile/app/push/push_messaging.dart';
import 'package:zeus_mobile/app/router.dart';
import 'package:zeus_mobile/features/auth/data/auth_repository.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_controller.dart';

import '../helpers.dart';

class _FakeMessaging implements PushMessaging {
  _FakeMessaging(this.calls);

  final List<String> calls;
  String value = 'T1';
  final refreshes = StreamController<String>();
  final tapped = StreamController<Map<String, dynamic>>();

  @override
  Future<String?> token() async => value;
  @override
  Stream<String> get tokenRefreshes => refreshes.stream;
  @override
  Stream<Map<String, dynamic>> get taps => tapped.stream;
  @override
  Future<void> deleteToken() async => calls.add('deleteToken');
  @override
  Future<void> requestPermission() async => calls.add('permission');
}

class _FakeDevices implements PushDevices {
  _FakeDevices(this.calls);

  final List<String> calls;
  bool offline = false;

  @override
  Future<void> register(String token) async {
    calls.add('put $token');
    if (offline) throw const NetworkFailure();
  }

  @override
  Future<void> unregister(String token) async {
    calls.add('delete $token');
    if (offline) throw const NetworkFailure();
  }
}

class _UsersApi implements api.UsersApi {
  api.DeviceRegistration? sent;

  @override
  dynamic noSuchMethod(Invocation i) {
    sent = i.namedArguments[#deviceRegistration] as api.DeviceRegistration;
    return Future.value(Response<void>(requestOptions: RequestOptions()));
  }
}

/// `push_*` texts of an Android or an iOS resource file.
Map<String, String> _texts(String path, String pattern) => {
  for (final m in RegExp(pattern).allMatches(File(path).readAsStringSync()))
    m[1]!: m[2]!,
};

class _Auth extends FakeAuthRepository {
  _Auth(this.log);

  final List<String> log;

  @override
  Future<void> logout() async => log.add('logout');
}

void main() {
  late List<String> calls;
  late _FakeMessaging fcm;
  late _FakeDevices devices;

  ProviderContainer start(Role? role, {bool firebase = true}) {
    calls = [];
    fcm = _FakeMessaging(calls);
    devices = _FakeDevices(calls);
    final c = ProviderContainer(
      overrides: [
        initialRoleProvider.overrideWithValue(role),
        initialOnboardingSeenProvider.overrideWithValue(true),
        authRepositoryProvider.overrideWithValue(_Auth(calls)),
        pushDevicesProvider.overrideWithValue(devices),
        if (firebase) pushMessagingProvider.overrideWithValue(fcm),
      ],
    );
    addTearDown(c.dispose);
    c.read(pushControllerProvider);
    return c;
  }

  test('signed out → nothing; sign in → token; refresh → new token', () async {
    final c = start(null);
    await pumpEventQueue();
    expect(calls, isEmpty);
    c.read(sessionProvider.notifier).state = Role.client;
    await pumpEventQueue();
    fcm
      ..value = 'T2'
      ..refreshes.add('T2');
    await pumpEventQueue();
    expect(calls, ['put T1', 'put T2']);
  });

  test('logout: DELETE goes before the tokens are cleared', () async {
    final c = start(Role.client);
    await pumpEventQueue();
    await c.read(authControllerProvider.notifier).logout();
    await pumpEventQueue();
    expect(calls, ['put T1', 'delete T1', 'logout', 'deleteToken']);
  });

  test('offline: logout still works, the next sign-in registers', () async {
    final c = start(Role.client);
    devices.offline = true;
    await c.read(authControllerProvider.notifier).logout();
    expect(c.read(sessionProvider), isNull);
    devices.offline = false;
    c.read(sessionProvider.notifier).state = Role.partner;
    await pumpEventQueue();
    expect(calls, containsAllInOrder(['logout', 'put T1']));
  });

  test('expired session → the token dies on the phone', () async {
    final c = start(Role.client);
    await pumpEventQueue();
    c.read(sessionProvider.notifier).state = null;
    await pumpEventQueue();
    expect(calls, ['put T1', 'deleteToken']);
  });

  test('build without Firebase: logout works, nothing is sent', () async {
    final c = start(Role.client, firebase: false);
    c.read(pushControllerProvider).askPermission();
    await c.read(authControllerProvider.notifier).logout();
    await pumpEventQueue();
    expect(calls, ['logout']);
  });

  test('tap opens the session; not for a partner, not without an id', () async {
    String path(ProviderContainer c) =>
        c.read(routerProvider).routeInformationProvider.value.uri.toString();
    final c = start(Role.client);
    fcm.tapped.add({'type': 'charging_completed'});
    await pumpEventQueue();
    expect(path(c), '/login'); // the start location, before the first redirect
    fcm.tapped.add({'type': 'charging_completed', 'sessionId': 's1'});
    await pumpEventQueue();
    expect(path(c), '/client/session/s1');

    final p = start(Role.partner);
    fcm.tapped.add({'type': 'charging_completed', 'sessionId': 's1'});
    await pumpEventQueue();
    expect(path(p), '/login');
  });

  test('a partner is asked on entry, a client only on a charge', () async {
    final c = start(null);
    c.read(sessionProvider.notifier).state = Role.partner;
    await pumpEventQueue();
    expect(calls, ['put T1', 'permission']);

    start(Role.client);
    await pumpEventQueue();
    expect(calls, ['put T1']);
  });

  test('failed payment → wallet; station offline → its card', () async {
    String path(ProviderContainer c) =>
        c.read(routerProvider).routeInformationProvider.value.uri.toString();
    const payment = {'type': 'payment_failed', 'topupId': 't1'};
    const station = {'type': 'station_offline', 'stationId': 's1'};
    for (final (role, data, expected) in [
      (Role.client, payment, '/client/profile/wallet'),
      (Role.partner, station, '/partner/stations/s1'),
      // Not for this role: stays where it was.
      (Role.partner, payment, '/login'),
      (Role.client, station, '/login'),
    ]) {
      final c = start(role);
      fcm.tapped.add(data);
      await pumpEventQueue();
      expect(path(c), expected);
    }
  });

  test('the phone is registered with its own platform', () async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final p in [TargetPlatform.iOS, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = p;
      final users = _UsersApi();
      await PushDevices(users).register('T1');
      expect(users.sent!.platform.value, p.name.toLowerCase());
    }
  });

  test('every push has a text on both platforms, in both languages', () {
    for (final (lang, values) in [('ru', 'values'), ('kk', 'values-kk')]) {
      final ios = _texts(
        'ios/Runner/$lang.lproj/Localizable.strings',
        r'"(push_\w+)" = "([^"]+)";',
      );
      final android = _texts(
        'android/app/src/main/res/$values/strings.xml',
        r'name="(push_\w+)">([^<]+)<',
      );
      expect(ios, android);
      // Every type the server sends (spec notifications): iOS shows the bare
      // key when there is no text.
      expect(ios.keys, {
        for (final type in [
          'charging_started',
          'charging_low_balance',
          'charging_completed',
          'charging_failed',
          'support_reply',
          'payment_failed',
          'station_offline',
        ]) ...['push_${type}_title', 'push_${type}_body'],
      });
    }
  });

  test('support reply opens the chat of the signed-in role', () async {
    String path(ProviderContainer c) =>
        c.read(routerProvider).routeInformationProvider.value.uri.toString();
    final p = start(Role.partner);
    fcm.tapped.add({'type': 'support_reply', 'ticketId': 't1'});
    await pumpEventQueue();
    expect(path(p), '/partner/support');

    final c = start(Role.client);
    fcm.tapped.add({'type': 'support_reply', 'ticketId': 't1'});
    await pumpEventQueue();
    expect(path(c), '/client/support');
  });
}
