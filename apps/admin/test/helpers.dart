import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/app.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_admin/features/auth/data/auth_repository.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_core/zeus_core.dart';

/// Scripted repository: set the next failure, read what was called.
class FakeAuthRepository implements AuthRepository {
  AppFailure? otpFailure;
  AppFailure? verifyFailure;
  final calls = <String>[];

  @override
  Future<void> requestOtp(String phone) async {
    calls.add('otp $phone');
    if (otpFailure case final f?) throw f;
  }

  @override
  Future<void> verify(String phone, String code) async {
    calls.add('verify $phone $code');
    if (verifyFailure case final f?) throw f;
  }

  @override
  Future<void> logout() async => calls.add('logout');
}

/// The whole admin app at 1440×900 with a fake auth repository.
Future<ProviderContainer> pumpAdmin(
  WidgetTester tester, {
  required bool signedIn,
  FakeAuthRepository? auth,
}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://localhost/v1'),
      ),
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionProvider.notifier).state = signedIn;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const ZeusAdminApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
