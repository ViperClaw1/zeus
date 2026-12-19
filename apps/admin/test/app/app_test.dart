import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../helpers.dart';

void main() {
  group('adminRedirect', () {
    test('signed out → login only', () {
      expect(adminRedirect(role: null, location: '/stations'), '/login');
      expect(adminRedirect(role: null, location: '/'), '/login');
      expect(adminRedirect(role: null, location: '/login'), isNull);
      expect(adminRedirect(role: null, location: '/login/code'), isNull);
    });

    test('signed in → never login', () {
      expect(adminRedirect(role: Role.admin, location: '/login'), '/stations');
      expect(adminRedirect(role: Role.admin, location: '/'), '/stations');
      expect(adminRedirect(role: Role.admin, location: '/users'), isNull);
    });

    test('accountant → finance only; unknown paths still reach the 404', () {
      String? to(String location) =>
          adminRedirect(role: Role.accountant, location: location);
      for (final closed in ['/login', '/', '/stations', '/users/u1']) {
        expect(to(closed), '/finance');
      }
      expect(to('/finance'), isNull);
      expect(to('/usersx'), isNull);
    });
  });

  testWidgets('opens on stations; sidebar switches sections', (tester) async {
    await pumpAdmin(tester, signedIn: true);
    expect(
      find.text('Мониторинг и управление зарядными станциями · 1 станция'),
      findsOneWidget,
    );
    // Stations: sidebar item + topbar title; the sidebar counts stations.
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
    expect(find.textContaining('Мониторинг'), findsNothing);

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
    expect(find.text('Раздел появится позже'), findsNothing);

    await tester.tap(find.text('Финансы и аналитика'));
    await tester.pumpAndSettle();
    expect(find.text('Раздел появится позже'), findsOneWidget);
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

  testWidgets('accountant: finance only, stations are not even loaded', (
    tester,
  ) async {
    final stations = FakeStationsRepository();
    final container = await pumpAdmin(
      tester,
      signedIn: true,
      role: Role.accountant,
      stations: stations,
    );
    // Sidebar item + topbar title.
    expect(find.text('Финансы и аналитика'), findsNWidgets(2));
    expect(find.text('Станции'), findsNothing);
    expect(find.text('Настройки'), findsNothing);
    expect(find.text('Администратор'), findsNothing);
    expect(find.text('К станциям'), findsNothing);
    expect(stations.lists, 0);

    await tester.tap(find.byType(ZeusProfileButton));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'Настройки'), findsNothing);
    expect(find.widgetWithText(MenuItemButton, 'Выйти'), findsOneWidget);

    container.read(routerProvider).go('/stations');
    await tester.pumpAndSettle();
    expect(find.text('Финансы и аналитика'), findsNWidgets(2));

    container.read(routerProvider).go('/nope');
    await tester.pumpAndSettle();
    await tester.tap(find.text('К финансам'));
    await tester.pumpAndSettle();
    expect(find.text('Финансы и аналитика'), findsNWidgets(2));
  });
}
