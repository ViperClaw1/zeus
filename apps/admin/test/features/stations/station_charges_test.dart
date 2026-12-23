import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_admin/features/stations/domain/station_charge.dart';
import 'package:zeus_core/zeus_core.dart';

import '../../helpers.dart';

void main() {
  StationCharge session(String id, {String? client}) => (
    charge: charge(id),
    client: client == null ? null : (id: 'u-$id', title: client),
  );

  Future<GoRouter> open(
    WidgetTester tester,
    FakeStationsRepository repo,
  ) async {
    final container = await pumpAdmin(tester, signedIn: true, stations: repo);
    final router = container.read(routerProvider)..go('/stations/s1');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Сессии зарядки'));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('rows: time, connector, client link, deleted client', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      ..sessions = [session('a', client: 'Азамат К.'), session('b')];
    final router = await open(tester, repo);
    expect(repo.chargeCalls, ['s1 null']);
    expect(find.text('05.12 · 14:30'), findsNWidgets(2));
    expect(find.text('14:40'), findsNWidgets(2));
    expect(find.text('CCS2 · 120 кВт'), findsNWidgets(2));
    expect(find.text('Аккаунт удалён'), findsOneWidget);
    expect(find.text(formatTenge(12000)), findsNWidgets(2));
    expect(find.text('Показать ещё'), findsNothing);

    await tester.tap(find.text('Азамат К.'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/users/u-a');
  });

  testWidgets('«Показать ещё» appends the next page', (tester) async {
    final repo = FakeStationsRepository()
      ..sessions = [
        session('a', client: 'A'),
        session('b', client: 'B'),
        session('c', client: 'C'),
      ];
    await open(tester, repo);
    expect(find.text('C'), findsNothing);
    await tester.ensureVisible(find.text('Показать ещё'));
    await tester.tap(find.text('Показать ещё'));
    await tester.pumpAndSettle();
    expect(repo.chargeCalls, ['s1 null', 's1 b']);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Показать ещё'), findsNothing);
  });

  testWidgets('error, retry, then empty', (tester) async {
    final repo = FakeStationsRepository()
      ..chargesFailure = const NetworkFailure();
    await open(tester, repo);
    expect(find.text('Повторить'), findsOneWidget);

    repo.chargesFailure = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(repo.chargeCalls, hasLength(2));
    expect(find.text('Зарядок ещё не было'), findsOneWidget);
  });
}
