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
