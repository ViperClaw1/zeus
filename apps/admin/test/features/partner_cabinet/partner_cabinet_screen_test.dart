import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  Finder button(String label) => find.widgetWithText(ZeusAdminButton, label);

  testWidgets('from the partner card: summary, stations, payouts; period', (
    tester,
  ) async {
    final cabinet = FakePartnerCabinet();
    final users = FakeUsersRepository([
      user(id: 'p1', role: Role.partner, name: 'ТОО Альфа'),
    ]);
    final c = await pumpAdmin(
      tester,
      signedIn: true,
      users: users,
      cabinet: cabinet,
    );
    c.read(routerProvider).go('/users/p1');
    await tester.pumpAndSettle();
    await tester.tap(button('Кабинет партнёра'));
    await tester.pumpAndSettle();

    expect(cabinet.calls, ['p1 day']);
    expect(find.text('1 онлайн'), findsOneWidget);
    expect(find.text('15\u00A0000\u00A0₸'), findsOneWidget);
    expect(find.text('Доля за 11.2026'), findsOneWidget);
    expect(find.text('40\u00A0000\u00A0₸'), findsOneWidget);
    expect(find.text('39\u00A0900\u00A0₸'), findsOneWidget);
    expect(find.text('ZEUS #2'), findsOneWidget);
    expect(find.text('Офлайн'), findsOneWidget);
    expect(find.text('03.12.2026 · № 42'), findsOneWidget);

    await tester.tap(find.widgetWithText(ZeusTabChip, 'Неделя'));
    await tester.pumpAndSettle();
    expect(cabinet.calls.last, 'p1 week');

    await tester.tap(find.byTooltip('К карточке'));
    await tester.pumpAndSettle();
    expect(button('Кабинет партнёра'), findsOneWidget);
  });

  testWidgets('no closed month; a failure → «Повторить»', (tester) async {
    final cabinet = FakePartnerCabinet()
      ..closedMonth = null
      ..failure = const NetworkFailure();
    final c = await pumpAdmin(tester, signedIn: true, cabinet: cabinet);
    c.read(routerProvider).go('/users/p1/cabinet');
    await tester.pumpAndSettle();
    expect(find.text('Повторить'), findsOneWidget);

    cabinet.failure = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Месяцы ещё не закрыты'), findsOneWidget);
  });

  testWidgets('a client card has no cabinet button', (tester) async {
    final c = await pumpAdmin(tester, signedIn: true);
    c.read(routerProvider).go('/users/u1');
    await tester.pumpAndSettle();
    expect(button('Кабинет партнёра'), findsNothing);
  });
}
