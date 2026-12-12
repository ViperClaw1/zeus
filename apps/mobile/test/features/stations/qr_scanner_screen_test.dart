import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zeus_mobile/features/stations/presentation/qr_scanner_screen.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

const _id = '3f2b8c1e-9a4d-4e6f-8b7a-1c2d3e4f5a6b';

/// Stands in for the native scanner: buttons «scan» a given code.
Widget fakeCamera(
  MobileScannerController controller,
  ValueChanged<String> onCode,
  Widget frame,
) => Stack(
  children: [
    frame,
    Column(
      children: [
        TextButton(
          onPressed: () => onCode('WIFI:S:cafe;;'),
          child: const Text('scan wifi'),
        ),
        TextButton(
          onPressed: () => onCode('https://zeus.kz/s/$_id?c=2'),
          child: const Text('scan zeus'),
        ),
      ],
    ),
  ],
);

Future<void> pumpScanner(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp.router(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: GoRouter(
        initialLocation: '/scan',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Text('home'),
            routes: [
              GoRoute(
                path: 'scan',
                builder: (_, _) => const QrScannerScreen(camera: fakeCamera),
              ),
            ],
          ),
          GoRoute(
            path: '/client/stations/:id',
            builder: (_, state) => Text(
              'station ${state.pathParameters['id']} '
              'c=${state.uri.queryParameters['c']}',
            ),
          ),
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('layout from the mockup', (tester) async {
    await pumpScanner(tester);
    expect(find.text('Сканирование QR-кода'), findsOneWidget);
    expect(find.text('Поместите QR-код в рамку'), findsOneWidget);
    expect(find.text('Фонарик'), findsOneWidget);
    expect(find.text('Галерея'), findsOneWidget);
    expect(find.text('Не получается отсканировать?'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'fits a 390×844 screen');
  });

  testWidgets('a foreign QR says so and keeps scanning', (tester) async {
    await pumpScanner(tester);
    await tester.tap(find.text('scan wifi'));
    await tester.pump();
    expect(find.text('Это не QR-код станции ZEUS'), findsOneWidget);
    expect(find.text('scan zeus'), findsOneWidget);
  });

  testWidgets('a station QR opens its card with the connector', (
    tester,
  ) async {
    await pumpScanner(tester);
    await tester.tap(find.text('scan zeus'));
    await tester.pumpAndSettle();
    expect(find.text('station $_id c=2'), findsOneWidget);
  });

  testWidgets('«Готово» goes back', (tester) async {
    await pumpScanner(tester);
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
