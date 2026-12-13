import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/app.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(
              flavor: Flavor.dev,
              apiBaseUrl: 'http://localhost/v1',
            ),
          ),
        ],
        child: const ZeusAdminApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens on stations; sidebar switches sections', (tester) async {
    await pumpApp(tester);
    expect(
      find.text('Мониторинг и управление зарядными станциями'),
      findsOneWidget,
    );
    // Stations: sidebar item + topbar title.
    expect(find.text('Станции'), findsNWidgets(2));

    await tester.tap(find.text('Пользователи'));
    // No page transition: the desktop zoom transition shook the whole UI.
    await tester.pump();
    final route = ModalRoute.of(
      tester.element(find.byType(AdminCard, skipOffstage: false).last),
    )!;
    expect(route.animation!.status, AnimationStatus.completed);
    await tester.pumpAndSettle();
    expect(find.text('Пользователи'), findsNWidgets(2));
    expect(
      find.text('Мониторинг и управление зарядными станциями'),
      findsNothing,
    );

    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Настройки'), findsNWidgets(2));
  });
}
