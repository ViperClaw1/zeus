import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  Future<GoRouter> open(
    WidgetTester tester,
    FakeStationsRepository repo, {
    String id = 's1',
    PickedFile? picked,
  }) async {
    final container = await pumpAdmin(
      tester,
      signedIn: true,
      stations: repo,
      picked: picked,
    );
    final router = container.read(routerProvider)..go('/stations/$id');
    await tester.pumpAndSettle();
    return router;
  }

  String path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

  testWidgets('a row opens the station, back keeps the search', (tester) async {
    final repo = FakeStationsRepository([
      station(),
      station(id: 's2', number: 'ZEUS #25'),
    ]);
    final router = (await pumpAdmin(
      tester,
      signedIn: true,
      stations: repo,
    )).read(routerProvider);
    await tester.enterText(find.byType(TextField), '#24');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ZEUS #24'));
    await tester.pumpAndSettle();
    expect(path(router), '/stations/s1');
    expect(find.text('Станции / ZEUS #24 · пр. Манаса, 101'), findsOneWidget);

    await tester.tap(find.byTooltip('К станциям'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #24'), findsOneWidget);
    expect(find.text('ZEUS #25'), findsNothing);
  });

  testWidgets('quick view opens the station', (tester) async {
    final router = (await pumpAdmin(
      tester,
      signedIn: true,
    )).read(routerProvider);
    await tester.tap(find.byTooltip('Быстрый просмотр'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть станцию'));
    await tester.pumpAndSettle();
    expect(path(router), '/stations/s1');
    expect(find.text('Информация о станции'), findsOneWidget);
  });

  testWidgets('totals of the day; another period asks again', (tester) async {
    final repo = FakeStationsRepository([
      station(partnerId: 'p1', partnerName: 'ТОО Альфа', barrier: true),
    ]);
    await open(tester, repo);
    expect(repo.statsCalls, ['s1 day null']);
    expect(find.text('1 ч 30 мин'), findsOneWidget);
    expect(find.text('Ср. сессия 30 мин'), findsOneWidget);
    expect(find.text('1 прервано'), findsOneWidget);
    expect(find.text(formatTenge(48000000)), findsOneWidget);
    expect(find.text('14:00 · 3 кВт·ч'), findsOneWidget);
    expect(find.text('2 зарядки · 4 кВт·ч'), findsOneWidget);
    expect(find.text('ТОО Альфа'), findsOneWidget);
    expect(find.text('+7 700 123 45 67'), findsOneWidget);

    await tester.tap(find.text('Месяц'));
    await tester.pumpAndSettle();
    expect(repo.statsCalls.last, 's1 month null');
  });

  testWidgets('stats failed: the station stays, retry', (tester) async {
    final repo = FakeStationsRepository()
      ..statsFailure = const NetworkFailure();
    await open(tester, repo);
    expect(find.text('Нет подключения к интернету'), findsOneWidget);
    expect(find.text('Информация о станции'), findsOneWidget);
    repo.statsFailure = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('1 ч 30 мин'), findsOneWidget);
  });

  testWidgets('unknown id; offline banner', (tester) async {
    final router = await open(
      tester,
      FakeStationsRepository([station(online: false)]),
      id: 'nope',
    );
    expect(find.textContaining('Станция не найдена'), findsOneWidget);
    router.go('/stations/s1');
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #24 не на связи'), findsOneWidget);
  });

  testWidgets('unlock: confirm, the answer, a refusal', (tester) async {
    final repo = FakeStationsRepository([
      station(connectors: [ConnectorStatus.charging]),
    ]);
    await open(tester, repo);
    Future<void> unlock() async {
      await tester.ensureVisible(find.byKey(const ValueKey('unlock-1')));
      await tester.tap(find.byKey(const ValueKey('unlock-1')));
      await tester.pumpAndSettle();
    }

    final dialog = find.byType(ZeusConfirmDialog);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));

    await unlock();
    expect(find.textContaining('она остановится'), findsOneWidget);
    await tester.tap(inDialog('Отмена'));
    await tester.pumpAndSettle();
    expect(repo.unlocks, isEmpty);

    await unlock();
    await tester.tap(inDialog('Разблокировать'));
    await tester.pumpAndSettle();
    expect(repo.unlocks, ['s1 c1']);
    expect(find.text('ZEUS #24: коннектор разблокирован'), findsOneWidget);

    repo.outcome = (result: CommandResult.rejected, reason: 'UnlockFailed');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await unlock();
    await tester.tap(inDialog('Разблокировать'));
    await tester.pumpAndSettle();
    expect(
      find.text('ZEUS #24: станция отказала (UnlockFailed)'),
      findsOneWidget,
    );
  });

  testWidgets('photos: add, a refusal, delete with confirm', (tester) async {
    final repo = FakeStationsRepository();
    await open(
      tester,
      repo,
      picked: (name: 'a.jpg', bytes: Uint8List(3)),
    );
    final add = find.byKey(const Key('add-photo'));
    final thumbs = find.byType(Image);
    expect(find.textContaining('Фото ещё нет'), findsOneWidget);

    repo.failure = const UnsupportedPhotoFailure();
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('Нужно фото JPEG, PNG или WebP'), findsOneWidget);
    expect(thumbs, findsNothing);

    repo.failure = null;
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(thumbs, findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Удалить'));
    await tester.tap(find.byTooltip('Удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(repo.photoCalls.last, 'delete s1 http://localhost/a.jpg');
    expect(thumbs, findsNothing);
  });
}
