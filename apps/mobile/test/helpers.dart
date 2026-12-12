import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/auth/data/auth_repository.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_controller.dart';
import 'package:zeus_mobile/features/stations/data/location_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';

/// Scripted repository: set the next failure / role, read what was called.
class FakeAuthRepository implements AuthRepository {
  AppFailure? otpFailure;
  AppFailure? verifyFailure;
  Role verifyRole = Role.client;
  final calls = <String>[];

  @override
  Future<void> requestOtp(String phone, Role mode) async {
    calls.add('otp $phone ${mode.name}');
    if (otpFailure case final f?) throw f;
  }

  @override
  Future<Role> verify(String phone, String code, Role mode) async {
    calls.add('verify $phone $code ${mode.name}');
    if (verifyFailure case final f?) throw f;
    return verifyRole;
  }

  @override
  Future<void> logout() async => calls.add('logout');
}

/// Location without the platform: [me] or «no permission» (null).
class FakeLocation implements LocationRepository {
  FakeLocation([this.me]);

  final LatLon? me;

  @override
  Future<LatLon?> current({bool openSettings = false}) async => me;
}

/// The real map needs the native 2GIS SDK; an error keeps it unbuilt.
class _NoStations implements StationsRepository {
  @override
  Future<StationDetails> details(String id) => throw UnimplementedError();

  @override
  Future<List<Station>> list() async => throw const NetworkFailure();
}

/// In-memory onboarding flag.
class FakeFlagsStorage implements FlagsStorage {
  bool onboardingSeen = false;

  @override
  Future<bool> readOnboardingSeen() async => onboardingSeen;

  @override
  Future<void> markOnboardingSeen() async => onboardingSeen = true;
}

/// The real app (router, l10n, theme) with fake repository and storage.
/// Starts past the onboarding unless [flags] says it was not seen.
Future<ProviderContainer> pumpZeusApp(
  WidgetTester tester, {
  required FakeAuthRepository repo,
  Role? initialRole,
  FakeFlagsStorage? flags,
  Locale locale = const Locale('ru'),
  int balance = 12443400,
}) async {
  // MaterialApp resolves against the device's preferred locales list.
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://test'),
      ),
      authRepositoryProvider.overrideWithValue(repo),
      initialRoleProvider.overrideWithValue(initialRole),
      if (flags != null) ...[
        flagsStorageProvider.overrideWithValue(flags),
        initialOnboardingSeenProvider.overrideWithValue(flags.onboardingSeen),
      ],
      stationsRepositoryProvider.overrideWithValue(_NoStations()),
      stationsSocketProvider.overrideWithValue(null),
      balanceProvider.overrideWith((_) => balance),
      locationRepositoryProvider.overrideWithValue(FakeLocation()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const ZeusApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
