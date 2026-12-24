import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_admin/features/cameras/domain/camera.dart';
import 'package:zeus_admin/features/cameras/presentation/cameras_controller.dart';
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_video.dart';
import 'package:zeus_core/zeus_core.dart';

import '../../helpers.dart';

void main() {
  const cams = <AdminCamera>[
    (id: 'c1', stationId: 's1', name: 'Камера 1 · Въезд'),
    (id: 'c2', stationId: 's1', name: 'Камера 2 · Коннекторы 1–2'),
    (id: 'c3', stationId: 's2', name: 'Камера 1 · Парковка'),
  ];
  final stations = FakeStationsRepository([
    station(),
    station(id: 's2', number: 'ZEUS #25', address: 'ул. Абая, 5'),
  ]);

  Future<GoRouter> open(
    WidgetTester tester,
    FakeCameras cameras, {
    String path = '/cameras',
  }) async {
    final container = await pumpAdmin(
      tester,
      signedIn: true,
      stations: stations,
      cameras: cameras,
    );
    final router = container.read(routerProvider)..go(path);
    await tester.pumpAndSettle();
    return router;
  }

  String path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

  testWidgets('no cameras yet → says so', (tester) async {
    await open(tester, FakeCameras());
    expect(find.text('Камеры ещё не подключены'), findsOneWidget);
  });

  testWidgets('tiles by station, the filter and the count', (tester) async {
    await open(tester, FakeCameras(cams));
    expect(
      find.text('Видеонаблюдение на станциях · 3 камеры'),
      findsOneWidget,
    );
    expect(find.text('ZEUS #24 · пр. Манаса, 101'), findsNWidgets(2));
    expect(find.text('Подключение…'), findsNWidgets(3));

    await tester.tap(find.text('ZEUS #25'));
    await tester.pumpAndSettle();
    expect(find.text('Камера 1 · Парковка'), findsOneWidget);
    expect(find.text('Камера 1 · Въезд'), findsNothing);

    await tester.tap(find.text('4×4'));
    await tester.pumpAndSettle();
    expect(find.text('Камера 1 · Парковка'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a tile opens full screen; another camera; back keeps the filter',
    (
      tester,
    ) async {
      final router = await open(tester, FakeCameras(cams));
      await tester.tap(find.text('ZEUS #24'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Камера 1 · Въезд'));
      await tester.pumpAndSettle();
      expect(path(router), '/cameras/c1');
      expect(find.text('Камеры станции · 2'), findsOneWidget);
      expect(find.text('ZEUS #24 · пр. Манаса, 101'), findsOneWidget);

      await tester.tap(find.text('Камера 2 · Коннекторы 1–2'));
      await tester.pumpAndSettle();
      expect(path(router), '/cameras/c2');

      await tester.tap(find.text('Все камеры'));
      await tester.pumpAndSettle();
      expect(path(router), '/cameras');
      expect(find.text('Камера 1 · Парковка'), findsNothing);
    },
  );

  testWidgets('unknown camera', (tester) async {
    await open(tester, FakeCameras(cams), path: '/cameras/nope');
    expect(find.text('Камера не найдена'), findsOneWidget);
  });

  testWidgets('a failed list retries', (tester) async {
    final failing = FakeCameras(cams)..failure = const NetworkFailure();
    await open(tester, failing);
    failing.failure = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(failing.lists, 2);
    expect(find.text('Камера 1 · Въезд'), findsOneWidget);
  });

  testWidgets('«Перезагрузить камеры» reconnects every player', (tester) async {
    final container = await pumpAdmin(
      tester,
      signedIn: true,
      stations: stations,
      cameras: FakeCameras(cams),
    );
    container.read(routerProvider).go('/cameras');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Перезагрузить камеры'));
    await tester.pump();
    expect(container.read(cameraRestartProvider), 1);
  });

  test('WHEP on the API host under /media/webrtc', () {
    expect(
      whepUrl('https://zeus.kz/api/v1', 'c1'),
      'https://zeus.kz/media/webrtc/c1/whep',
    );
  });
}
