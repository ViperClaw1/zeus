import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_badges.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  Future<FakeUsersRepository> open(
    WidgetTester tester, [
    FakeUsersRepository? repository,
  ]) async {
    final users = repository ?? FakeUsersRepository();
    await pumpAdmin(tester, signedIn: true, users: users);
    await tester.tap(find.text('Пользователи'));
    await tester.pumpAndSettle();
    users.calls.clear();
    return users;
  }

  Finder field(String key) => find.byKey(Key(key));
  Finder button(String label) => find.widgetWithText(ZeusAdminButton, label);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  test('initials: two words at most, signs skipped', () {
    expect(initials('ОсОО «Энерджи Плюс»'), 'ОЭ');
    expect(initials('rin'), 'R');
    expect((initials(null), initials('«»')), (null, null));
  });

  testWidgets('rows: money only where it exists, statuses, tiles', (
    tester,
  ) async {
    await open(
      tester,
      FakeUsersRepository([
        user(balance: 1245000, sessions: 48, charging: true),
        user(id: 'u2', name: null, balance: 5000, blocked: true),
        user(id: 'u3', name: 'Гульнара', role: Role.accountant),
      ]),
    );
    expect(find.text(formatTenge(1245000)), findsOneWidget);
    expect(find.text('48'), findsOneWidget);
    expect(find.text('Заряжает'), findsOneWidget);
    expect(find.text('Заблокирован'), findsOneWidget);
    // No name → the phone instead of it, next to the phone column.
    expect(find.text('+7 700 123 45 67'), findsNWidgets(4));
    // Balance and charges of the accountant.
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text(formatTenge(1250000)), findsOneWidget);
    expect(find.text('Ср. ${formatTenge(625000)}'), findsOneWidget);
  });

  testWidgets('search waits for a pause, a tab keeps it', (tester) async {
    final users = await open(tester);
    await tester.enterText(find.byType(TextField), 'Аза');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'Азамат');
    await tester.pump(const Duration(milliseconds: 200));
    expect(users.calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ZeusTabChip, 'Партнёры'));
    expect(users.calls, ['list null "Азамат" 0', 'list partner "Азамат" 0']);
    expect(find.text('Пользователи не найдены'), findsOneWidget);
  });

  testWidgets('the last row of a page deleted → the page before', (
    tester,
  ) async {
    final users = await open(
      tester,
      FakeUsersRepository([
        for (var i = 0; i < 21; i++) user(id: 'u$i', name: 'Клиент $i'),
      ]),
    );
    await tap(tester, find.byTooltip('Следующая страница'));
    expect(find.text('Показано 1 из 21'), findsOneWidget);
    await tap(tester, find.byTooltip('Удалить'));
    expect(find.text('Удалить: Клиент 20?'), findsOneWidget);
    expect(users.calls, isNot(contains('delete u20')));
    await tap(tester, find.widgetWithText(FilledButton, 'Удалить'));
    expect(users.calls, contains('delete u20'));
    expect(find.text('Показано 20 из 20'), findsOneWidget);
  });

  testWidgets('delete refused → the reason, the row stays', (tester) async {
    final users = await open(tester);
    users.failure = const BalanceNotZeroFailure();
    await tap(tester, find.byTooltip('Удалить'));
    await tap(tester, find.widgetWithText(FilledButton, 'Удалить'));
    expect(find.text('Удалить нельзя: на счёте есть деньги'), findsOneWidget);
    expect(find.text('Азамат Касымов'), findsOneWidget);
  });

  testWidgets('add: a whole phone is needed, a refusal keeps the form', (
    tester,
  ) async {
    final users = await open(tester);
    await tap(tester, button('Добавить пользователя'));
    await tap(tester, find.text('Бухгалтер'));
    final submit = button('Добавить бухгалтера');
    await tester.enterText(field('user-name'), ' Гульнара ');
    await tester.enterText(field('user-phone'), '8 701 222');
    await tester.pump();
    expect(tester.widget<ZeusAdminButton>(submit).onPressed, isNull);
    expect(find.textContaining('целиком'), findsOneWidget);

    await tester.enterText(field('user-phone'), '8 701 222 33 44');
    await tester.pump();
    users.failure = const UserExistsFailure();
    await tap(tester, submit);
    expect(find.textContaining('уже есть аккаунт'), findsOneWidget);

    users.failure = null;
    await tap(tester, submit);
    expect(users.calls, contains('create +77012223344 accountant Гульнара'));
    expect(find.text('Новый пользователь'), findsNothing);
    expect(find.text('Гульнара'), findsOneWidget);
  });

  testWidgets('edit: an emptied name is cleared, the block is sent', (
    tester,
  ) async {
    final users = await open(tester);
    await tap(tester, find.byTooltip('Редактировать'));
    await tester.enterText(field('user-name'), '  ');
    await tap(tester, find.byType(ZeusAdminSwitch));
    await tap(tester, button('Сохранить'));
    expect(users.calls.first, 'update u1 null true');
    expect(find.text('Заблокирован'), findsOneWidget);
  });

  testWidgets('the list failed → retry', (tester) async {
    final users = FakeUsersRepository()..listFailure = const NetworkFailure();
    await open(tester, users);
    users.listFailure = null;
    await tap(tester, find.text('Повторить'));
    expect(find.text('Азамат Касымов'), findsOneWidget);
  });
}
