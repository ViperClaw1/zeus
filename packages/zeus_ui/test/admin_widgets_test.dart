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

  testWidgets('tab chip and pagination report taps', (tester) async {
    var tapped = false;
    final pages = <int>[];
    await pump(
      tester,
      Column(
        children: [
          ZeusTabChip(
            label: 'Онлайн',
            count: 12,
            selected: false,
            onTap: () => tapped = true,
          ),
          ZeusPagination(
            caption: 'Показано 8 из 20',
            page: 0,
            pageCount: 3,
            onPage: pages.add,
            previousTooltip: 'Назад',
            nextTooltip: 'Вперёд',
          ),
        ],
      ),
    );
    await tester.tap(find.text('Онлайн'));
    expect(tapped, isTrue);
    expect(find.text('12'), findsOneWidget);

    // First page: «back» is disabled.
    await tester.tap(find.byTooltip('Назад'));
    await tester.tap(find.text('3'));
    await tester.tap(find.byTooltip('Вперёд'));
    expect(pages, [2, 1]);
  });

  testWidgets('pagination: many pages → ends and neighbours', (tester) async {
    await pump(
      tester,
      ZeusPagination(
        caption: '',
        page: 5,
        pageCount: 40,
        onPage: (_) {},
        previousTooltip: 'Назад',
        nextTooltip: 'Вперёд',
      ),
    );
    for (final shown in ['1', '5', '6', '7', '40']) {
      expect(find.text(shown), findsOneWidget, reason: shown);
    }
    expect(find.text('…'), findsNWidgets(2));
    expect(find.text('4'), findsNothing);
  });

  testWidgets('search field reports input', (tester) async {
    final typed = <String>[];
    await pump(
      tester,
      ZeusAdminSearchField(hint: 'Поиск', onChanged: typed.add),
    );
    expect(find.text('Поиск'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'манаса');
    expect(typed, ['манаса']);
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

  testWidgets('drawer: filter chips and switch report taps, dim closes', (
    tester,
  ) async {
    final chips = <String>[];
    final switches = <bool>[];
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => ZeusAdminDrawer.show<void>(
            context,
            width: 460,
            radius: 24,
            child: Column(
              children: [
                ZeusFilterChip(
                  label: 'CCS2',
                  selected: true,
                  onTap: () => chips.add('CCS2'),
                ),
                ZeusFilterChip(
                  label: 'GB/T',
                  selected: false,
                  onTap: () => chips.add('GB/T'),
                ),
                ZeusAdminSwitch(value: false, onChanged: switches.add),
              ],
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('✓'), findsOneWidget); // only the selected chip
    await tester.tap(find.text('GB/T'));
    await tester.tap(find.byType(ZeusAdminSwitch));
    expect(chips, ['GB/T']);
    expect(switches, [true]);

    await tester.tapAt(const Offset(100, 100)); // the dim
    await tester.pumpAndSettle();
    expect(find.text('GB/T'), findsNothing);
  });

  testWidgets('selected icon button is dark with a white glyph', (
    tester,
  ) async {
    await pump(
      tester,
      ZeusAdminIconButton(
        icon: ZeusIcons.filter,
        tooltip: 'Фильтры',
        selected: true,
        onPressed: () {},
      ),
    );
    final glyph = tester.widget<ZeusIcon>(find.byType(ZeusIcon));
    expect(glyph.color, ZeusColors.surfaceCard);
  });
}
