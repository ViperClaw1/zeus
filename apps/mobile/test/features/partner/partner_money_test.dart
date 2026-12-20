import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/router.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/domain/partner_profile.dart';

import '../../helpers.dart';
import 'fakes.dart';

void main() {
  late FakePartner partner;
  late List<String> shared;
  setUp(() {
    partner = FakePartner();
    shared = [];
  });

  Future<void> open(WidgetTester tester, String path) async {
    tester.view
      ..physicalSize = const Size(390, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpZeusApp(
      tester,
      repo: FakeAuthRepository(),
      initialRole: Role.partner,
      partner: partner,
      sharer:
          (bytes, {required name, required mimeType, required origin}) async {
            expect(origin, isNotNull, reason: 'an iPad needs it');
            shared.add('$name ${bytes.length}');
          },
    );
    unawaited(container.read(routerProvider).push(path));
    await tester.pumpAndSettle();
  }

  testWidgets('finance: debt, months, payouts; month by station', (
    tester,
  ) async {
    await open(tester, '/partner/finance');
    expect(find.text(nb('45 700 ₸')), findsOneWidget);
    expect(find.text(nb('Выплачено 154 300 ₸')), findsOneWidget);
    expect(find.text(nb('Начислено 200 000 ₸')), findsOneWidget);
    expect(find.text(nb('154 300 ₸ · 17 декабря')), findsOneWidget);
    expect(find.text('Платёжное поручение № 1182'), findsOneWidget);

    await tester.tap(find.text(nb('Ноябрь 2026 · 200 000 ₸')));
    await tester.pumpAndSettle();
    expect(find.text('Аренда:'), findsOneWidget);
    expect(find.text(nb('-200 000 ₸')), findsOneWidget);
    expect(find.text(nb('400 000 ₸')), findsOneWidget);
    expect(find.text('Доля 50%:'), findsOneWidget);
  });

  testWidgets('nothing closed and paid yet', (tester) async {
    partner
      ..accrualList = []
      ..payoutList = const Payouts(owed: 0, items: []);
    await open(tester, '/partner/finance');
    expect(
      find.text('Доля появится после закрытия первого месяца'),
      findsOneWidget,
    );
    expect(find.text('Выплат пока нет'), findsOneWidget);
  });

  testWidgets('all payouts by month', (tester) async {
    Payout payout(String id, int month) => Payout(
      id: id,
      amount: 100000,
      reference: id,
      paidOn: DateTime(2026, month, 5),
    );
    partner.payoutList = Payouts(
      owed: 0,
      items: [payout('1', 12), payout('2', 12), payout('3', 11)],
    );
    await open(tester, '/partner/finance/payouts');
    expect(find.text(nb('3 000 ₸')), findsOneWidget);
    expect(find.text('Декабрь 2026'), findsOneWidget);
    expect(find.text('Ноябрь 2026'), findsOneWidget);
  });

  group('report', () {
    testWidgets('a chosen station → a file in the share sheet', (
      tester,
    ) async {
      await open(tester, '/partner/finance/report');
      await tester.tap(find.byKey(const Key('reportStation')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ZEUS #21').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сформировать отчёт'));
      await tester.pumpAndSettle();
      expect(partner.calls, contains('report 21'));
      expect(
        shared.single,
        matches(r'^zeus-\d{4}-\d\d-01-\d{4}-\d\d-\d\d\.xlsx 5$'),
      );
    });

    testWidgets('a failure is told, nothing is shared', (tester) async {
      partner.failures['report'] = const NetworkFailure();
      await open(tester, '/partner/finance/report');
      await tester.tap(find.text('Сформировать отчёт'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(shared, isEmpty);
    });
  });

  group('profile', () {
    testWidgets('header; logout can be cancelled', (tester) async {
      await open(tester, '/partner/profile');
      expect(find.text('ЭП'), findsOneWidget);
      expect(find.text('2 станции · доля 50%'), findsOneWidget);
      await tester.tap(find.text('Выйти'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(find.text('ЭП'), findsOneWidget);
    });

    testWidgets('did not load → the way out stays', (tester) async {
      partner.failures['profile'] = const NetworkFailure();
      await open(tester, '/partner/profile');
      expect(find.text('Повторить'), findsOneWidget);
      expect(find.text('Выйти'), findsOneWidget);
    });

    testWidgets('not filled in yet → dashes', (tester) async {
      partner.profileData = const PartnerProfile(
        phone: '+77012223344',
        stationsTotal: 0,
        ratesBp: [],
      );
      await open(tester, '/partner/profile/company');
      expect(find.text('—'), findsWidgets);
      expect(find.text('Ежемесячно'), findsOneWidget);
    });

    testWidgets('contract: open-ended; a document goes to the share sheet', (
      tester,
    ) async {
      await open(tester, '/partner/profile/contract');
      expect(find.text('№ 18/07-24'), findsOneWidget);
      expect(find.text('Действует'), findsOneWidget);
      expect(find.text('с 18.07.2026, бессрочный'), findsOneWidget);
      await tester.tap(find.text('Договор № 18/07-24'));
      await tester.pumpAndSettle();
      expect(shared, ['Договор № 18-07-24.pdf 3']);
    });

    testWidgets('contract over; the storage is down', (tester) async {
      partner
        ..profileData = PartnerProfile(
          phone: '+77012223344',
          stationsTotal: 1,
          ratesBp: const [5000],
          contractNumber: '1',
          contractFrom: DateTime(2025),
          contractTo: DateTime(2025, 12, 31),
        )
        ..failures['document'] = const StorageUnavailableFailure();
      await open(tester, '/partner/profile/contract');
      expect(find.text('Истёк'), findsOneWidget);
      await tester.tap(find.text('Договор № 18/07-24'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Файлы временно недоступны'), findsOneWidget);
      expect(shared, isEmpty);
    });

    testWidgets('settings: the language changes', (tester) async {
      await open(tester, '/partner/profile/settings');
      await tester.tap(find.byKey(const Key('language')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Қазақша').last);
      await tester.pumpAndSettle();
      expect(find.text('Қазақша'), findsOneWidget);
      expect(find.text('Настройки'), findsNothing);
    });
  });
}
