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
    expect(repo.calls, ['otp +77001234567 client']);
    expect(find.text('Введите код подтверждения'), findsOneWidget);
    expect(find.text('Повторная отправка смс через 60 сек'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'verify +77001234567 000000 client');
    expect(container.read(sessionProvider), Role.client);
    expect(find.byType(ClientHomeScreen), findsOneWidget);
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

  testWidgets('partner: unknown number stays on phone screen', (tester) async {
    repo.otpFailure = const PartnerNotFoundFailure();
    await pumpZeusApp(tester, repo: repo);
    await tester.tap(find.text('Я партнёр'));
    await tester.pumpAndSettle();
    expect(find.text('Вход для партнёров'), findsOneWidget);

    await enterPhone(tester);
    expect(repo.calls, ['otp +77001234567 partner']);
    expect(find.text('Номер не зарегистрирован как партнёр'), findsOneWidget);
    expect(find.text('Введите код подтверждения'), findsNothing);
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
    expect(find.text('Кабинет партнёра появится здесь'), findsOneWidget);

    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });
}
