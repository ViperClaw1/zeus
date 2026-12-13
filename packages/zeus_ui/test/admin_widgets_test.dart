import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  }

  testWidgets('sidebar: selection spans items and bottom items', (
    tester,
  ) async {
    final taps = <int>[];
    var loggedOut = false;
    await pump(
      tester,
      ZeusSidebar(
        title: 'ZEUS',
        subtitle: 'Админ-панель',
        sectionLabel: 'Управление',
        items: const [
          ZeusSidebarItem(icon: ZeusIcons.flash, label: 'Станции', badge: '3'),
          ZeusSidebarItem(icon: ZeusIcons.users, label: 'Пользователи'),
        ],
        bottomItems: const [
          ZeusSidebarItem(icon: ZeusIcons.settings, label: 'Настройки'),
        ],
        selected: 0,
        onSelect: taps.add,
        userName: 'Админ',
        userRole: 'Администратор',
        onLogout: () => loggedOut = true,
        logoutTooltip: 'Выйти',
      ),
    );
    expect(find.text('УПРАВЛЕНИЕ'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Пользователи'));
    await tester.tap(find.text('Настройки'));
    await tester.tap(find.byTooltip('Выйти'));
    expect(taps, [1, 2]);
    expect(loggedOut, isTrue);
  });

  testWidgets('topbar: title, subtitle, profile button', (tester) async {
    var opened = false;
    await pump(
      tester,
      ZeusTopbar(
        title: 'Станции',
        subtitle: 'Мониторинг',
        actions: [
          ZeusProfileButton(name: 'Админ', onPressed: () => opened = true),
        ],
      ),
    );
    expect(find.text('Станции'), findsOneWidget);
    expect(find.text('Мониторинг'), findsOneWidget);
    await tester.tap(find.text('Админ'));
    expect(opened, isTrue);
  });

  testWidgets('admin button: disabled without onPressed', (tester) async {
    await pump(
      tester,
      const Center(
        child: ZeusAdminButton(
          label: 'Перезагрузить',
          icon: ZeusIcons.refresh,
          type: ZeusAdminButtonType.secondary,
          onPressed: null,
        ),
      ),
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.enabled, isFalse);
    expect(tester.getSize(find.byType(FilledButton)).height, 46);
  });

  testWidgets('status chip and KPI tile render their texts', (tester) async {
    await pump(
      tester,
      const Column(
        children: [
          ZeusStatusChip(label: 'Ошибка', tone: ZeusStatusTone.error),
          SizedBox(
            width: 300,
            child: ZeusKpiTile(
              value: '24',
              label: 'Станций всего',
              icon: ZeusIcons.flash,
            ),
          ),
        ],
      ),
    );
    expect(find.text('Ошибка'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('Станций всего'), findsOneWidget);
  });

  testWidgets('empty state: texts and actions', (tester) async {
    var tapped = false;
    await pump(
      tester,
      ZeusEmptyState(
        icon: ZeusIcons.users,
        title: 'Раздел появится позже',
        message: 'Мы работаем над ним',
        actions: [
          ZeusAdminButton(label: 'К станциям', onPressed: () => tapped = true),
        ],
      ),
    );
    expect(find.text('Раздел появится позже'), findsOneWidget);
    expect(find.text('Мы работаем над ним'), findsOneWidget);
    await tester.tap(find.text('К станциям'));
    expect(tapped, isTrue);
  });

  testWidgets('confirm dialog: true on confirm, false on cancel', (
    tester,
  ) async {
    final results = <bool>[];
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await ZeusConfirmDialog.show(
              context,
              icon: ZeusIcons.refresh,
              title: 'Перезагрузить станцию?',
              message: 'Станция будет недоступна 1–2 минуты.',
              confirmLabel: 'Перезагрузить',
              cancelLabel: 'Отмена',
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Перезагрузить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(results, [true, false]);
  });
}
