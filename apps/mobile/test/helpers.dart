import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/features/auth/data/auth_repository.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';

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

/// The real app (router, l10n, theme) with a fake repository.
Future<ProviderContainer> pumpZeusApp(
  WidgetTester tester, {
  required FakeAuthRepository repo,
  Role? initialRole,
  Locale locale = const Locale('ru'),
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
      // The real map needs the native 2GIS SDK; an error keeps it unbuilt.
      stationsProvider.overrideWith((_) => throw const NetworkFailure()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const ZeusApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
