import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_screen.dart';

import '../../helpers.dart';

void main() {
  late FakeFlagsStorage flags;

  setUp(() => flags = FakeFlagsStorage());

  testWidgets('three slides → «Начать» → login, flag saved', (tester) async {
    await pumpZeusApp(tester, repo: FakeAuthRepository(), flags: flags);
    expect(find.text('Энергия\nдля движения'), findsOneWidget);

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Зарядка\nвсегда рядом'), findsOneWidget);

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Всё под\nконтролем'), findsOneWidget);
    expect(find.text('Далее'), findsNothing);

    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    expect(find.text('Введите номер телефона'), findsOneWidget);
    expect(flags.onboardingSeen, isTrue);
  });

  testWidgets('«Пропустить» goes straight to login', (tester) async {
    await pumpZeusApp(tester, repo: FakeAuthRepository(), flags: flags);

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    expect(find.text('Введите номер телефона'), findsOneWidget);
    expect(flags.onboardingSeen, isTrue);
  });

  group('gap under «Пропустить»', () {
    Future<double> gap(WidgetTester tester, {required bool gestureNav}) async {
      final ratio = tester.view.devicePixelRatio;
      tester.view.viewPadding = FakeViewPadding(bottom: 48 * ratio);
      tester.view.systemGestureInsets = FakeViewPadding(
        left: gestureNav ? 24 * ratio : 0,
        bottom: gestureNav ? 24 * ratio : 0,
      );
      addTearDown(() {
        tester.view.resetViewPadding();
        tester.view.resetSystemGestureInsets();
      });
      await pumpZeusApp(tester, repo: FakeAuthRepository(), flags: flags);
      final screen = tester.getSize(find.byType(OnboardingScreen)).height;
      return screen - tester.getBottomLeft(find.text('Пропустить')).dy;
    }

    final android = TargetPlatformVariant.only(TargetPlatform.android);

    testWidgets(
      'Android three-button bar adds a gap over the inset',
      (tester) async =>
          expect(await gap(tester, gestureNav: false), greaterThan(48 + 18)),
      variant: android,
    );

    testWidgets(
      'Android gesture nav keeps the inset only',
      (tester) async =>
          expect(await gap(tester, gestureNav: true), lessThan(48 + 18)),
      variant: android,
    );

    testWidgets(
      'iOS keeps the inset only',
      (tester) async =>
          expect(await gap(tester, gestureNav: false), lessThan(48 + 18)),
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });

  testWidgets('seen once → not shown on the next start', (tester) async {
    flags.onboardingSeen = true;
    await pumpZeusApp(tester, repo: FakeAuthRepository(), flags: flags);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });

  testWidgets('signed-in user skips it even if the flag is missing', (
    tester,
  ) async {
    await pumpZeusApp(
      tester,
      repo: FakeAuthRepository(),
      flags: flags,
      initialRole: Role.partner,
    );
    expect(find.byType(OnboardingScreen), findsNothing);
  });
}
