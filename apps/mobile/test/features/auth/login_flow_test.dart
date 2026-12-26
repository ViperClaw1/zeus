import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/client_home_screen.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  late FakeAuthRepository repo;

  setUp(() => repo = FakeAuthRepository());

  bool nextEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

  Future<void> enterPhone(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('phone')), '7001234567');
    await tester.tap(find.byKey(const Key('termsBox')));
    await tester.pump();
    await tester.tap(find.byType(ZeusButton));
    await tester.pumpAndSettle();
  }

  testWidgets('client: phone → code → client home', (tester) async {
    final container = await pumpZeusApp(tester, repo: repo);
    expect(find.text('Введите номер телефона'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('phone')), '700123');
    await tester.pump();
    expect(nextEnabled(tester), isFalse, reason: '10 digits required');

    await tester.enterText(find.byKey(const Key('phone')), '7001234567');
    await tester.pump();
    expect(nextEnabled(tester), isFalse, reason: 'terms not accepted');
    await tester.tap(find.byKey(const Key('termsBox')));
    await tester.pump();
    expect(nextEnabled(tester), isTrue);
    await tester.tap(find.byKey(const Key('termsBox')));
    await tester.pump();
    expect(nextEnabled(tester), isFalse, reason: 'unchecking blocks again');

    await enterPhone(tester);
    expect(repo.calls, ['otp +77001234567 ru']);
    expect(find.text('Введите код подтверждения'), findsOneWidget);
    expect(find.text('Повторная отправка смс через 60 сек'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'verify +77001234567 000000');
    expect(container.read(sessionProvider), Role.client);
    expect(find.byType(ClientHomeScreen), findsOneWidget);
  });

  testWidgets('the code comes in the language of the app, resent too', (
    tester,
  ) async {
    await pumpZeusApp(tester, repo: repo, locale: const Locale('kk'));
    await enterPhone(tester);
    await tester.pump(const Duration(seconds: 61));
    await tester.tap(find.text('Қайта жіберу'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['otp +77001234567 kk', 'otp +77001234567 kk']);
  });

  testWidgets('phone input keeps focus (keyboard stays) on taps elsewhere', (
    tester,
  ) async {
    await pumpZeusApp(tester, repo: repo);
    bool focused() => tester
        .widget<TextField>(find.byKey(const Key('phone')))
        .focusNode!
        .hasFocus;
    expect(focused(), isTrue);
    await tester.tap(find.byKey(const Key('termsBox')));
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.pump();
    expect(focused(), isTrue);
  });

  group('keyboard', () {
    int shows(WidgetTester tester) => tester.testTextInput.log
        .where((c) => c.method == 'TextInput.show')
        .length;
    void keyboard(WidgetTester tester, double height) =>
        tester.view.viewInsets = FakeViewPadding(bottom: height);

    testWidgets('cold start: asked again until it is really there', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await pumpZeusApp(tester, repo: repo);
      tester.testTextInput.log.clear();
      await tester.pump(const Duration(milliseconds: 600));
      expect(shows(tester), greaterThanOrEqualTo(2));

      keyboard(tester, 800);
      await tester.pump(const Duration(milliseconds: 300));
      tester.testTextInput.log.clear();
      await tester.pump(const Duration(seconds: 2));
      expect(shows(tester), 0);
    });

    testWidgets('never comes (hardware keyboard) → stops asking', (
      tester,
    ) async {
      await pumpZeusApp(tester, repo: repo);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      tester.testTextInput.log.clear();
      await tester.pump(const Duration(seconds: 2));
      expect(shows(tester), 0);
    });

    testWidgets(
      'iOS: hidden by the user → comes back on both screens',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        addTearDown(tester.view.reset);
        Future<void> hideAndExpectBack() async {
          keyboard(tester, 800);
          await tester.pump(const Duration(seconds: 6));
          tester.testTextInput.log.clear();
          keyboard(tester, 0);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(shows(tester), greaterThan(0));
        }

        await pumpZeusApp(tester, repo: repo);
        await hideAndExpectBack();
        await enterPhone(tester);
        await tester.tap(find.text('Далее'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('code')), findsOneWidget);
        await hideAndExpectBack();
      },
    );

    group('Android: «Back» hides the keyboard', () {
      Future<void> shownThenHidden(WidgetTester tester) async {
        keyboard(tester, 800);
        await tester.pump(const Duration(seconds: 6));
        tester.testTextInput.log.clear();
        keyboard(tester, 0);
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
      }

      testWidgets('stays down, so the next «Back» reaches the app', (
        tester,
      ) async {
        addTearDown(tester.view.reset);
        await pumpZeusApp(tester, repo: repo);
        await shownThenHidden(tester);
        expect(shows(tester), 0);
      });

      testWidgets('tap on the field brings it back', (tester) async {
        addTearDown(tester.view.reset);
        await pumpZeusApp(tester, repo: repo);
        await shownThenHidden(tester);
        await tester.tap(find.byKey(const Key('phone')));
        await tester.pump();
        expect(shows(tester), greaterThan(0));
      });

      testWidgets('back in the app brings it back', (tester) async {
        addTearDown(tester.view.reset);
        await pumpZeusApp(tester, repo: repo);
        await shownThenHidden(tester);
        tester.binding
          ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
          ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(shows(tester), greaterThan(0));
      });
    });

    testWidgets('not called up over the terms', (tester) async {
      await pumpZeusApp(tester, repo: repo);
      await tester.tap(find.byKey(const Key('termsLink')));
      await tester.pumpAndSettle();
      tester.testTextInput.log.clear();
      await tester.pump(const Duration(seconds: 2));
      expect(shows(tester), 0);
    });
  });

  testWidgets('terms link opens placeholder and does not check the box', (
    tester,
  ) async {
    await pumpZeusApp(tester, repo: repo);
    await tester.enterText(find.byKey(const Key('phone')), '7001234567');
    await tester.tap(find.byKey(const Key('termsLink')));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon...'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(nextEnabled(tester), isFalse, reason: 'only the checkbox unlocks');
    expect(
      tester.widget<TextField>(find.byKey(const Key('phone'))).controller!.text,
      '7001234567',
      reason: 'input kept',
    );
  });

  testWidgets('no partner switch; server role partner → partner home', (
    tester,
  ) async {
    repo.verifyRole = Role.partner;
    final container = await pumpZeusApp(tester, repo: repo);
    expect(find.text('Я партнёр'), findsNothing);

    await enterPhone(tester);
    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tester.pumpAndSettle();
    expect(container.read(sessionProvider), Role.partner);
    expect(find.text('Мои станции'), findsOneWidget);
  });

  testWidgets('+996: 9 digits, masked on the code screen', (
    tester,
  ) async {
    await pumpZeusApp(tester, repo: repo);
    await tester.enterText(find.byKey(const Key('phone')), '7001234567');
    await tester.tap(find.byKey(const Key('country')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsNothing, reason: 'pick mode');
    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('phone'), skipOffstage: false),
          )
          .focusNode!
          .hasFocus,
      isTrue,
      reason: 'keyboard stays while picking',
    );
    expect(find.byKey(const Key('country-kz')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('phone'), skipOffstage: false),
      '1112223334',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('country-kg')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('country-kg')), findsNothing);
    expect(
      tester.widget<TextField>(find.byKey(const Key('phone'))).controller!.text,
      '700123456',
      reason: 'cut to 9 digits',
    );

    await tester.tap(find.byKey(const Key('termsBox')));
    await tester.pump();
    expect(nextEnabled(tester), isTrue);
    await tester.tap(find.byType(ZeusButton));
    await tester.pumpAndSettle();
    expect(repo.calls, ['otp +996700123456 ru']);
    expect(find.textContaining('+996 ••• ••• •• 56'), findsOneWidget);
  });

  testWidgets('wrong code shows error; resend unlocks after 60 s', (
    tester,
  ) async {
    repo.verifyFailure = const OtpInvalidFailure();
    await pumpZeusApp(tester, repo: repo);
    await enterPhone(tester);

    await tester.enterText(find.byKey(const Key('code')), '111111');
    await tester.pumpAndSettle();
    expect(find.text('Код введен неверно'), findsOneWidget);

    await tester.pump(const Duration(seconds: 60));
    await tester.tap(find.text('Отправить повторно'));
    await tester.pumpAndSettle();
    expect(repo.calls.where((c) => c.startsWith('otp')), hasLength(2));
    expect(find.text('Повторная отправка смс через 60 сек'), findsOneWidget);
  });

  testWidgets('saved partner role opens partner home; logout → login', (
    tester,
  ) async {
    await pumpZeusApp(tester, repo: repo, initialRole: Role.partner);
    expect(find.text('Мои станции'), findsOneWidget);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти из аккаунта?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ZeusButton, 'Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });
}
