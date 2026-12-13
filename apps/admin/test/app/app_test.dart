import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/router.dart';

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
}
