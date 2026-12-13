import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../helpers.dart';

void main() {
  group('adminRedirect', () {
    test('signed out → login only', () {
      expect(adminRedirect(signedIn: false, location: '/stations'), '/login');
      expect(adminRedirect(signedIn: false, location: '/'), '/login');
      expect(adminRedirect(signedIn: false, location: '/login'), isNull);
      expect(adminRedirect(signedIn: false, location: '/login/code'), isNull);
    });

    test('signed in → never login', () {
      expect(adminRedirect(signedIn: true, location: '/login'), '/stations');
      expect(adminRedirect(signedIn: true, location: '/'), '/stations');
      expect(adminRedirect(signedIn: true, location: '/users'), isNull);
    });
  });

  testWidgets('opens on stations; sidebar switches sections', (tester) async {
    await pumpAdmin(tester, signedIn: true);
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

  testWidgets('logout from the sidebar → login screen', (tester) async {
    final auth = FakeAuthRepository();
    await pumpAdmin(tester, signedIn: true, auth: auth);
    await tester.tap(find.byTooltip('Выйти'));
    await tester.pumpAndSettle();
    expect(auth.calls, ['logout']);
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });

  testWidgets('profile menu: settings and logout', (tester) async {
    final auth = FakeAuthRepository();
    await pumpAdmin(tester, signedIn: true, auth: auth);
    await tester.tap(find.byType(ZeusProfileButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Настройки'), findsNWidgets(2));

    await tester.tap(find.byType(ZeusProfileButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Выйти'));
    await tester.pumpAndSettle();
    expect(auth.calls, ['logout']);
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });

  testWidgets('unbuilt section → «Скоро» with a way to stations', (
    tester,
  ) async {
    await pumpAdmin(tester, signedIn: true);
    // Stations itself: no «К станциям».
    expect(find.text('Раздел появится позже'), findsOneWidget);
    expect(find.text('К станциям'), findsNothing);

    await tester.tap(find.text('Финансы и аналитика'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('К станциям'));
    await tester.pumpAndSettle();
    expect(find.text('Станции'), findsNWidgets(2));
  });

  testWidgets('unknown path → 404 in the shell', (tester) async {
    final container = await pumpAdmin(tester, signedIn: true);
    container.read(routerProvider).go('/nope');
    await tester.pumpAndSettle();
    expect(find.text('Страница не найдена'), findsOneWidget);
    expect(find.text('Ошибка 404'), findsOneWidget);
    expect(find.text('Похоже, эта станция разрядилась'), findsOneWidget);

    await tester.tap(find.text('К станциям'));
    await tester.pumpAndSettle();
    expect(find.text('Станции'), findsNWidgets(2));
  });
}
