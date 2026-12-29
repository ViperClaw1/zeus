import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/support_socket.dart';
import 'package:zeus_mobile/features/support/data/support_repository.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';
import 'package:zeus_mobile/features/support/presentation/support_chat_screen.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

import 'fake_support.dart';

/// The queue bar never stops moving: a few frames instead of pumpAndSettle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 1×1 PNG.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late FakeSupport server;

  Future<void> pump(WidgetTester tester, {PhotoPicker? pick}) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supportRepositoryProvider.overrideWithValue(server),
          supportSocketProvider.overrideWith((ref, _) => null),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: pick == null
              ? const SupportChatScreen()
              : SupportChatScreen(pickPhoto: pick),
        ),
      ),
    );
    await settle(tester);
  }

  setUp(() => server = FakeSupport());

  testWidgets(
    '01 start: greeting and topics; a topic → own message, 03 queue',
    (tester) async {
      await pump(tester);
      expect(find.text('Поддержка 24/7'), findsOneWidget);
      expect(find.textContaining('Поможем с зарядкой'), findsOneWidget);
      expect(find.text('С чем нужна помощь?'), findsOneWidget);

      await tester.tap(find.text('Оплата и возврат'));
      await settle(tester);
      expect(server.openedWith, SupportTopic.payment);
      expect(find.text('Оплата и возврат'), findsOneWidget); // now the message
      expect(find.text('Вы в очереди'), findsOneWidget);
      expect(find.text('С чем нужна помощь?'), findsNothing);
    },
  );

  testWidgets('07 not sent: the retry sends it with the same clientId', (
    tester,
  ) async {
    await pump(tester);
    server.sendFailure = const ValidationFailure();
    await tester.enterText(find.byType(TextField), 'Станция № 124');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Отправить'));
    await settle(tester);
    expect(find.text('Не удалось отправить сообщение'), findsOneWidget);
    expect(find.textContaining('Не отправлено'), findsOneWidget);

    server.sendFailure = null;
    await tester.tap(find.text('Повторить отправку'));
    await settle(tester);
    expect(find.text('Не удалось отправить сообщение'), findsNothing);
    expect(server.sends.toSet(), hasLength(1));
  });

  testWidgets('06 no network: the banner, the message waits', (tester) async {
    await pump(tester);
    server.sendFailure = const NetworkFailure();
    await tester.enterText(find.byType(TextField), 'Алло');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Отправить'));
    await settle(tester);
    expect(find.text('Нет подключения к интернету'), findsOneWidget);
    expect(find.text('Сообщения и черновик сохранены'), findsOneWidget);
    expect(find.text('Повторить отправку'), findsNothing);
  });

  testWidgets(
    'answer → quick replies; «Всё получилось» → 09 rating → 10 thanks → new question',
    (
      tester,
    ) async {
      server
        ..current = const SupportTicket(id: 't1', closed: false, rating: null)
        ..operator('Перезапустили станцию');
      await pump(tester);
      expect(find.text('Вы в очереди'), findsNothing);
      await tester.tap(find.text('Всё получилось'));
      await settle(tester);
      expect(find.textContaining('Диалог завершён'), findsOneWidget);
      expect(find.text('Мы помогли решить вопрос?'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.bySemanticsLabel('4'));
      await tester.pump();
      await tester.tap(find.text('Отправить оценку'));
      await settle(tester);
      expect(find.text('Спасибо за оценку!'), findsOneWidget);
      expect(find.text('Ваша оценка: 4 из 5'), findsOneWidget);

      await tester.tap(find.text('Задать новый вопрос'));
      await settle(tester);
      expect(find.text('С чем нужна помощь?'), findsOneWidget);
    },
  );

  testWidgets('«Отменить ожидание» closes without rating', (tester) async {
    server.current = const SupportTicket(id: 't1', closed: false, rating: null);
    await pump(tester);
    await tester.tap(find.text('Отменить ожидание'));
    await settle(tester);
    expect(find.text('Мы помогли решить вопрос?'), findsNothing);
    expect(find.text('Задать новый вопрос'), findsOneWidget);
  });

  testWidgets('08 photo: picked and sent', (tester) async {
    final bytes = _png;
    await pump(tester, pick: () async => XFile.fromData(bytes, name: 'p.jpg'));
    await tester.tap(find.byTooltip('Фото'));
    await settle(tester);
    expect(server.stored.single.hasPhoto, isTrue);
  });

  group('hold an own message', () {
    Future<void> sent(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Отправить'));
      await settle(tester);
    }

    testWidgets(
      '«Изменить»: the text goes to the input, ✕ brings the draft back',
      (
        tester,
      ) async {
        await pump(tester);
        await sent(tester, 'Станция 12');
        await tester.enterText(find.byType(TextField), 'Черновик');
        await tester.longPress(find.text('Станция 12'));
        await settle(tester);
        await tester.tap(find.byTooltip('Изменить'));
        await settle(tester);
        expect(find.text('Редактирование'), findsOneWidget);
        expect(find.byTooltip('Фото'), findsNothing);
        expect(find.byTooltip('Изменить'), findsNothing);
        expect(tester.testTextInput.isVisible, isTrue);

        await tester.tap(find.byTooltip('Отмена'));
        await settle(tester);
        expect(find.text('Редактирование'), findsNothing);
        expect(find.text('Черновик'), findsOneWidget);

        await tester.longPress(find.text('Станция 12'));
        await settle(tester);
        await tester.tap(find.byTooltip('Изменить'));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'Станция 21');
        await tester.pump();
        await tester.tap(find.bySemanticsLabel('Отправить'));
        await settle(tester);
        expect(server.stored.single.text, 'Станция 21');
        expect(find.text('Станция 21'), findsOneWidget);
        expect(find.textContaining('изменено'), findsOneWidget);
        expect(find.text('Черновик'), findsOneWidget);
        expect(tester.testTextInput.isVisible, isFalse);
        expect(server.sends, hasLength(1)); // an edit, not a new message
      },
    );

    testWidgets('«Удалить» after the confirm leaves «Сообщение удалено»', (
      tester,
    ) async {
      await pump(tester);
      await sent(tester, 'Ошибся чатом');
      await tester.longPress(find.text('Ошибся чатом'));
      await settle(tester);
      await tester.tap(find.byTooltip('Удалить'));
      await settle(tester);
      expect(find.text('Удалить сообщение?'), findsOneWidget);
      await tester.tap(find.text('Отмена'));
      await settle(tester);
      expect(server.stored.single.deleted, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);

      await tester.longPress(find.text('Ошибся чатом'));
      await settle(tester);
      await tester.tap(find.byTooltip('Удалить'));
      await settle(tester);
      await tester.tap(find.text('Удалить')); // the confirm button
      await settle(tester);
      expect(server.stored.single.deleted, isTrue);
      expect(find.text('Сообщение удалено'), findsOneWidget);
      expect(find.text('Ошибся чатом'), findsNothing);

      // A deleted message has no menu.
      await tester.longPress(find.text('Сообщение удалено'));
      await settle(tester);
      expect(find.byTooltip('Изменить'), findsNothing);
    });

    testWidgets('a photo: only «Удалить»; the operator’s message: no menu', (
      tester,
    ) async {
      server
        ..current = const SupportTicket(id: 't1', closed: false, rating: null)
        ..operator('Перезапустили станцию');
      await pump(tester, pick: () async => XFile.fromData(_png, name: 'p.jpg'));
      await tester.tap(find.byTooltip('Фото'));
      await settle(tester);
      await tester.longPress(find.byType(Image));
      await settle(tester);
      expect(find.byTooltip('Удалить'), findsOneWidget);
      expect(find.byTooltip('Изменить'), findsNothing);
      await tester.tapAt(const Offset(20, 20));
      await settle(tester);

      await tester.longPress(find.text('Перезапустили станцию'));
      await settle(tester);
      expect(find.byTooltip('Удалить'), findsNothing);
    });

    testWidgets('a tap outside hides the icons, the keyboard stays closed', (
      tester,
    ) async {
      await pump(tester);
      await sent(tester, 'Станция 12');
      await tester.longPress(find.text('Станция 12'));
      await settle(tester);
      expect(find.byTooltip('Изменить'), findsOneWidget);
      await tester.tap(find.textContaining('Поможем с зарядкой'));
      await settle(tester);
      expect(find.byTooltip('Изменить'), findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('keyboard', () {
    testWidgets('hidden before the gallery opens, not back after it', (
      tester,
    ) async {
      bool? shownInGallery;
      await pump(
        tester,
        pick: () async {
          shownInGallery = tester.testTextInput.isVisible;
          return XFile.fromData(_png, name: 'p.jpg');
        },
      );
      await tester.showKeyboard(find.byType(TextField));
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.tap(find.byTooltip('Фото'));
      await settle(tester);
      expect(shownInGallery, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(server.stored.single.hasPhoto, isTrue);

      // The field works again after a tap.
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('a tap outside hides it, the draft stays', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), 'Черновик');
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.tap(find.textContaining('Поможем с зарядкой'));
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.text('Черновик'), findsOneWidget);
    });

    testWidgets('sending keeps it open', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), 'Алло');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Отправить'));
      await settle(tester);
      expect(server.stored.single.text, 'Алло');
      expect(tester.testTextInput.isVisible, isTrue);
    });
  });
}
