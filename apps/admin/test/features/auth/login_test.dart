import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/auth/presentation/code_screen.dart';
import 'package:zeus_core/zeus_core.dart';

import '../../helpers.dart';

void main() {
  Future<void> enterPhone(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('phone')), '7001234567');
    await tester.pump();
    await tester.tap(find.text('Получить код'));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    // The resend countdown is a periodic timer: dispose before the test ends.
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('phone → code → signed in on stations', (tester) async {
    final auth = FakeAuthRepository();
    await pumpAdmin(tester, signedIn: false, auth: auth);
    expect(find.text('Введите номер телефона'), findsOneWidget);

    await enterPhone(tester);
    expect(find.text('Введите код подтверждения'), findsOneWidget);
    expect(find.textContaining('+7 700 ••• •• 67'), findsOneWidget);
    expect(find.textContaining('1:00'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tester.pumpAndSettle();
    expect(auth.calls, ['otp +77001234567', 'verify +77001234567 000000']);
    expect(find.textContaining('Мониторинг и управление'), findsOne);
  });

  testWidgets('accountant signs in on finance', (tester) async {
    final auth = FakeAuthRepository()..role = Role.accountant;
    await pumpAdmin(tester, signedIn: false, auth: auth);
    await enterPhone(tester);
    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tester.pumpAndSettle();
    expect(find.text('Финансы и аналитика'), findsNWidgets(2));
  });

  testWidgets('not an admin (role_mismatch) → stays, says so', (tester) async {
    final auth = FakeAuthRepository()..verifyFailure = const ForbiddenFailure();
    await pumpAdmin(tester, signedIn: false, auth: auth);
    await enterPhone(tester);
    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tester.pumpAndSettle();
    expect(find.text('Вход только для сотрудников ZEUS'), findsOneWidget);
    expect(find.text('Введите код подтверждения'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('wrong code → error; editing clears it', (tester) async {
    final auth = FakeAuthRepository()
      ..verifyFailure = const OtpInvalidFailure();
    await pumpAdmin(tester, signedIn: false, auth: auth);
    await enterPhone(tester);
    await tester.enterText(find.byKey(const Key('code')), '111111');
    await tester.pumpAndSettle();
    expect(find.text('Код введён неверно'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('code')), '11111');
    await tester.pump();
    expect(find.text('Код введён неверно'), findsNothing);
    await unmount(tester);
  });

  testWidgets('code not sent (rate limit) → error under the phone', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..otpFailure = const RateLimitedFailure(Duration(seconds: 30));
    await pumpAdmin(tester, signedIn: false, auth: auth);
    await enterPhone(tester);
    expect(
      find.text('Слишком много попыток. Повторите через 30 сек'),
      findsOneWidget,
    );
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });

  test('countdown format', () {
    expect(formatCountdown(60), '1:00');
    expect(formatCountdown(54), '0:54');
  });
}
