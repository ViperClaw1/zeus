import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  Finder button(String label) => find.widgetWithText(ZeusAdminButton, label);
  Finder field(String key) => find.byKey(Key(key));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the list, then the card by a tap on the row.
  Future<void> open(
    WidgetTester tester,
    FakeUsersRepository users, {
    FakePartnersRepository? partners,
    PickedFile? picked,
  }) async {
    await pumpAdmin(
      tester,
      signedIn: true,
      users: users,
      partners: partners,
      picked: picked,
    );
    await tap(tester, find.text('Пользователи'));
    await tap(tester, find.text(users.users.first.title));
  }

  group('client', () {
    testWidgets('totals, history page by page, a failed page keeps it', (
      tester,
    ) async {
      final users = FakeUsersRepository([user(sessions: 4, balance: 73300)])
        ..history = [
          charge('a'),
          charge('b', state: ChargeState.interrupted),
          charge('c', cost: 99900),
        ];
      await open(tester, users);
      expect(find.text('Пользователи / Азамат Касымов'), findsOneWidget);
      expect(find.text('50 кВт·ч'), findsOneWidget);
      expect(find.text(formatTenge(600000)), findsOneWidget);
      expect(find.text('Ср. чек ${formatTenge(150000)}'), findsOneWidget);
      expect(find.text('12,5 кВт·ч'), findsOneWidget);
      expect(find.text('05.12 · 14:30'), findsNWidgets(2));
      expect(find.text('ZEUS #24'), findsNWidgets(2));
      expect(find.text('10 мин'), findsNWidgets(2));
      expect(find.text('Прервана'), findsOneWidget);

      users.chargesFailure = const NetworkFailure();
      await tap(tester, button('Показать ещё'));
      expect(find.text('Нет подключения к интернету'), findsOneWidget);
      expect(find.text('05.12 · 14:30'), findsNWidgets(2));

      users.chargesFailure = null;
      await tap(tester, button('Показать ещё'));
      expect(find.text(formatTenge(99900)), findsOneWidget);
      expect(button('Показать ещё'), findsNothing);
    });

    testWidgets('a running charge is refreshed until it ends', (tester) async {
      final running = charge('a', state: ChargeState.active, cost: 5300);
      final users = FakeUsersRepository([user(charging: true)])
        ..active = running
        ..history = [running];
      await open(tester, users);
      expect(find.textContaining('Заряжается сейчас · ZEUS #24'), findsOne);
      expect(find.textContaining('батарея 68%'), findsOneWidget);

      users.active = charge('a', state: ChargeState.active, cost: 10600);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      // The banner and the row of the history.
      expect(find.textContaining(formatTenge(10600)), findsNWidgets(2));

      users
        ..active = null
        ..history = [charge('a', cost: 15900)];
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.textContaining('Заряжается сейчас'), findsNothing);
      expect(find.text(formatTenge(15900)), findsOneWidget);
      users.calls.clear();
      await tester.pump(const Duration(seconds: 30));
      expect(users.calls, isEmpty);
    });

    testWidgets('block is confirmed, unblock is not', (tester) async {
      final users = FakeUsersRepository();
      await open(tester, users);
      await tap(tester, button('Заблокировать'));
      expect(users.calls, isNot(contains('update u1 Азамат Касымов true')));
      await tap(tester, find.widgetWithText(FilledButton, 'Отмена'));
      expect(users.calls, isNot(contains('update u1 Азамат Касымов true')));
      await tap(tester, button('Заблокировать'));
      await tap(
        tester,
        find.widgetWithText(FilledButton, 'Заблокировать').last,
      );
      expect(users.calls, contains('update u1 Азамат Касымов true'));
      expect(find.text('Заблокирован'), findsOneWidget);
      await tap(tester, button('Разблокировать'));
      expect(users.calls, contains('update u1 Азамат Касымов false'));
    });

    testWidgets('back: the list keeps its search', (tester) async {
      final users = FakeUsersRepository([
        user(),
        user(id: 'u2', name: 'Гульнара'),
      ]);
      await pumpAdmin(tester, signedIn: true, users: users);
      await tap(tester, find.text('Пользователи'));
      await tester.enterText(find.byType(TextField), 'Гуль');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Гульнара'));
      expect(find.byType(TextField), findsNothing);
      await tap(tester, find.byTooltip('К пользователям'));
      expect(find.text('Гуль'), findsOneWidget);
      expect(find.text('Азамат Касымов'), findsNothing);
    });

    testWidgets('deleted meanwhile → says so', (tester) async {
      final users = FakeUsersRepository()
        ..cardFailure = const NotFoundFailure();
      await open(tester, users);
      expect(find.textContaining('Пользователь не найден'), findsOneWidget);
    });
  });

  group('partner', () {
    final partner = user(
      id: 'p1',
      name: 'ТОО Альфа',
      role: Role.partner,
      balance: 5000000,
    );

    testWidgets(
      'requisites: wrong values are refused, the account is cleaned',
      (
        tester,
      ) async {
        final partners = FakePartnersRepository();
        await open(tester, FakeUsersRepository([partner]), partners: partners);
        expect(find.text(formatTenge(5000000)), findsOneWidget);
        expect(find.text('40%, 50%'), findsOneWidget);
        expect(find.text('История зарядок'), findsNothing);

        await tap(tester, button('Заполнить'));
        await tester.enterText(field('tax-id'), '123');
        await tester.enterText(field('email'), 'a@b');
        await tester.enterText(field('bank'), 'Kaspi Bank');
        await tester.enterText(field('account'), 'kz12 3456 7890');
        await tester.enterText(field('contract'), '18/07');
        await tap(tester, field('contract-from'));
        await tap(tester, find.text('ОК'));
        ZeusAdminButton save() => tester.widget(button('Сохранить'));
        expect(find.textContaining('12 цифр'), findsOneWidget);
        expect(find.text('Проверьте адрес'), findsOneWidget);
        expect(save().onPressed, isNull);

        await tester.enterText(field('tax-id'), '123456789012');
        await tester.enterText(field('email'), '');
        await tester.pump();
        partners.failure = const NetworkFailure();
        await tap(tester, button('Сохранить'));
        expect(find.text('Нет подключения к интернету'), findsOneWidget);
        partners.failure = null;
        await tap(tester, button('Сохранить'));
        expect(partners.calls.last, 'save p1 KZ1234567890 null null');
        expect(find.text('KZ1234567890'), findsOneWidget);
        expect(find.text('Бессрочный'), findsOneWidget);
      },
    );

    testWidgets('the contract cannot end before it starts', (tester) async {
      final partners = FakePartnersRepository()
        ..details = PartnerDetails(
          company: 'ТОО Альфа',
          taxId: '123456789012',
          contactName: null,
          email: null,
          bankName: 'Kaspi Bank',
          bankAccount: 'KZ1234567890',
          contractNumber: '7',
          contractFrom: DateTime(2026, 7, 18),
          contractTo: DateTime(2026, 7, 17),
        );
      await open(tester, FakeUsersRepository([partner]), partners: partners);
      await tap(tester, field('edit-requisites'));
      expect(find.text('Раньше начала договора'), findsOneWidget);
      expect(
        tester.widget<ZeusAdminButton>(button('Сохранить')).onPressed,
        isNull,
      );
      await tap(tester, find.byTooltip('Сделать бессрочным'));
      await tap(tester, button('Сохранить'));
      expect(partners.calls.last, 'save p1 KZ1234567890 null null');
    });

    testWidgets('documents: upload with a title, delete after a confirm', (
      tester,
    ) async {
      final partners = FakePartnersRepository();
      await open(
        tester,
        FakeUsersRepository([partner]),
        partners: partners,
        picked: (name: 'dogovor.PDF', bytes: Uint8List(1572864)),
      );
      expect(find.textContaining('Документов ещё нет'), findsOneWidget);
      await tap(tester, button('Загрузить PDF'));
      expect(find.text('dogovor.PDF · 1,5 МБ'), findsOneWidget);
      partners.failure = const StorageUnavailableFailure();
      await tap(tester, button('Загрузить'));
      expect(find.textContaining('Хранилище'), findsOneWidget);
      partners.failure = null;
      await tester.enterText(field('document-title'), 'Договор № 7');
      await tester.pump();
      await tap(tester, button('Загрузить'));
      expect(partners.calls.last, 'add p1 Договор № 7 1572864');
      expect(find.text('1,5 МБ · 20.12.2026'), findsOneWidget);

      await tap(tester, find.byTooltip('Удалить'));
      expect(partners.calls, isNot(contains('delete p1 new')));
      await tap(tester, find.widgetWithText(FilledButton, 'Удалить'));
      expect(partners.calls.last, 'delete p1 new');
      expect(find.text('Договор № 7'), findsNothing);
    });
  });
}
