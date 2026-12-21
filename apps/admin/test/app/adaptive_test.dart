import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/partner_payouts_drawer.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/station_month_drawer.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/filter_sheet.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_create_dialog.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_edit_dialog.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_quick_view.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/presentation/widgets/partner_form_dialog.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_create_dialog.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_edit_dialog.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../helpers.dart';

/// Every built section at a phone, a tablet and a desktop width: no overflow
/// (a RenderFlex overflow fails the test by itself).
void main() {
  const pages = [
    '/stations',
    '/stations/s1',
    '/users',
    '/users/u1',
    '/finance',
  ];
  for (final size in const [Size(320, 640), Size(768, 1024), Size(1440, 900)]) {
    testWidgets('${size.width.toInt()} px: all sections lay out', (
      tester,
    ) async {
      final users = FakeUsersRepository()..history = [charge('c1')];
      final container = await pumpAdmin(
        tester,
        signedIn: true,
        size: size,
        users: users,
      );
      for (final page in pages) {
        container.read(routerProvider).go(page);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: page);
      }
    });
  }

  testWidgets('narrow: the sidebar slides out from the menu button', (
    tester,
  ) async {
    await pumpAdmin(tester, signedIn: true, size: const Size(320, 640));
    expect(find.byType(ZeusSidebar), findsNothing);

    await tester.tap(find.byTooltip('Меню'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Пользователи'));
    await tester.pumpAndSettle();
    expect(find.byType(ZeusSidebar), findsNothing);
    expect(find.text('Пользователи'), findsOneWidget); // the topbar title
  });

  testWidgets('narrow: stations are cards, no table head', (tester) async {
    await pumpAdmin(tester, signedIn: true, size: const Size(320, 640));
    expect(find.text('Действия'), findsNothing);
    // The page scrolls as a whole: the card is under the KPI tiles.
    await tester.scrollUntilVisible(
      find.text('Перезагрузить'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(AdminPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Перезагрузить'), findsOneWidget);
  });

  testWidgets('320 px: login screens lay out', (tester) async {
    await pumpAdmin(tester, signedIn: false, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField).first, '7001234567');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('320 px: dialogs and side panels lay out', (tester) async {
    final stations = FakeStationsRepository();
    await pumpAdmin(
      tester,
      signedIn: true,
      size: const Size(320, 640),
      stations: stations,
    );
    final draft = await stations.draft('s1');
    final openers = <String, void Function(BuildContext)>{
      'filters': FilterSheet.show,
      'quick view': (c) => StationQuickView.show(c, 's1'),
      'new station': StationCreateDialog.show,
      'edit station': (c) => StationEditDialog.show(c, station(), draft),
      'new user': UserCreateDialog.show,
      'edit user': (c) => UserEditDialog.show(c, user()),
      'partner': (c) => PartnerFormDialog.show(
        c,
        partnerId: 'p1',
        profile: const PartnerProfile(
          name: 'ТОО Альфа',
          details: null,
          stations: 2,
          ratesBp: [5000],
        ),
      ),
      'month': (c) => StationMonthDrawer.show(
        c,
        networkStats().stations.first,
        DateTime(2026, 11),
      ),
      'payouts': (c) => PartnerPayoutsDrawer.show(
        c,
        const PayoutPartner(id: 'p1', name: 'ТОО Альфа', stations: 2),
      ),
    };
    for (final MapEntry(key: name, value: open) in openers.entries) {
      final context = tester.element(find.byType(AdminPage));
      open(context);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: name);
      Navigator.of(context, rootNavigator: true).pop();
      await tester.pumpAndSettle();
    }
  });
}
