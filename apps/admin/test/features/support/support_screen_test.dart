import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/features/support/presentation/widgets/ticket_list.dart';
import 'package:zeus_admin/l10n/app_localizations_ru.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  final l = AppLocalizationsRu();

  /// The section away: its 30 s polls stop with it.
  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  Future<FakeSupport> open(
    WidgetTester tester, {
    FakeSupport? server,
    Size size = const Size(1600, 1000),
  }) async {
    final support = server ?? FakeSupport();
    final c = await pumpAdmin(
      tester,
      signedIn: true,
      support: support,
      size: size,
    );
    // Narrow windows hide the sidebar in a drawer.
    c.read(routerProvider).go('/support');
    await tester.pumpAndSettle();
    return support;
  }

  test('ago: minutes, hours, yesterday, the date', () {
    final now = DateTime.utc(2026, 12, 22, 15);
    expect(ago(l, now.subtract(const Duration(seconds: 20)), now), 'сейчас');
    expect(ago(l, now.subtract(const Duration(minutes: 5)), now), '5 мин');
    expect(ago(l, now.subtract(const Duration(hours: 2)), now), '2 ч');
    expect(ago(l, DateTime.utc(2026, 12, 21, 9), now), 'вчера');
    expect(ago(l, DateTime.utc(2026, 12, 1, 9), now), '01.12.2026');
  });

  testWidgets('list on the open ones, counters, a status chip reloads', (
    tester,
  ) async {
    final server = await open(
      tester,
      server: FakeSupport([
        aTicket(),
        aTicket(id: 'b2c3d4e5-0000', closed: true, subject: null, name: null),
      ]),
    );
    expect(find.text('Шлагбаум не открывается'), findsOneWidget);
    expect(find.text('Нурлан Бакиров · Клиент'), findsOneWidget);
    expect(find.text('5 мин'), findsOneWidget);
    expect(find.text('4,8'), findsOneWidget);
    expect(find.text('По 3 отзывам'), findsOneWidget);
    expect(find.text('Выберите обращение'), findsOneWidget);
    expect(server.calls.last, 'list open "" null');

    await tester.tap(find.widgetWithText(ZeusTabChip, 'Закрытые'));
    await tester.pumpAndSettle();
    expect(server.calls.last, 'list closed "" null');
    expect(find.text('Без текста — только фото'), findsOneWidget);
    await done(tester);
  });

  testWidgets('a ticket opens the chat and details; an answer is sent', (
    tester,
  ) async {
    final server = FakeSupport()..user('Шлагбаум не открывается');
    await open(tester, server: server);
    await tester.tap(find.byType(TicketCard));
    await tester.pumpAndSettle();
    expect(find.text('Нурлан Бакиров · #a1b2c3'), findsOneWidget);
    expect(find.text('Детали обращения'), findsOneWidget);
    expect(find.text('+7 700 550 11 22'), findsWidgets);

    await tester.enterText(find.byKey(const Key('reply')), '  Открываю  ');
    await tester.tap(find.byKey(const Key('send')));
    await tester.pumpAndSettle();
    expect(server.stored.first.text, 'Открываю');
    expect(find.textContaining('✓'), findsOneWidget);
    await done(tester);
  });

  testWidgets('a photo goes as its own message', (tester) async {
    final server = FakeSupport();
    await pumpAdmin(
      tester,
      signedIn: true,
      support: server,
      size: const Size(1600, 1000),
      picked: (name: 'p.png', bytes: Uint8List.fromList([1, 2, 3])),
    );
    await tester.tap(find.text('Техподдержка'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TicketCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Прикрепить фото'));
    await tester.pumpAndSettle();
    expect(server.lastPhoto?.name, 'p.png');
    expect(server.stored.single.hasPhoto, isTrue);
    await done(tester);
  });

  testWidgets('close asks first, then the answer field is gone', (
    tester,
  ) async {
    final server = await open(tester);
    await tester.tap(find.byType(TicketCard));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ZeusAdminButton, 'Закрыть обращение'));
    await tester.pumpAndSettle();
    expect(find.text('Закрыть обращение #a1b2c3?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(ZeusConfirmDialog),
        matching: find.widgetWithText(FilledButton, 'Закрыть обращение'),
      ),
    );
    await tester.pumpAndSettle();
    expect(server.calls, contains('close ${aTicket().id}'));
    expect(find.byKey(const Key('reply')), findsNothing);
    expect(find.textContaining('Обращение закрыто'), findsOneWidget);
    await done(tester);
  });

  testWidgets(
    'narrow: the list, then the chat with back; details in a dialog',
    (
      tester,
    ) async {
      await open(tester, size: const Size(700, 1000));
      expect(find.text('Выберите обращение'), findsNothing);
      await tester.tap(find.byType(TicketCard));
      await tester.pumpAndSettle();
      expect(find.byType(TicketCard), findsNothing);
      await tester.tap(find.byTooltip('Детали обращения'));
      await tester.pumpAndSettle();
      expect(find.text('Категория'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5)); // outside the dialog
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();
      expect(find.byType(TicketCard), findsOneWidget);
      await done(tester);
    },
  );

  test('withState keeps the author', () {
    final t = aTicket().withState(closed: true);
    expect(
      (t.closed, t.author, t.topic),
      (true, 'Нурлан Бакиров', SupportTopic.charging),
    );
  });
}
