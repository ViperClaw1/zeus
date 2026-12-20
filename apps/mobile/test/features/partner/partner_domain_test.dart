import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/domain/partner_profile.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/domain/quiet_time.dart';

import 'fakes.dart';

void main() {
  group('quiet time', () {
    final day = DateTime.utc(2026, 11, 20);
    List<StatsBucket> hours(List<int> wh) => [
      for (final (h, e) in wh.indexed)
        StatsBucket(
          from: day.add(Duration(hours: h)),
          revenue: 0,
          sessions: 0,
          energyWh: e,
        ),
    ];
    DateTime at(int hour, [int minute = 0]) =>
        day.add(Duration(hours: hour, minutes: minute));

    test('the longest run of the least loaded hours', () {
      expect(quietTime(hours([0, 5, 0, 0, 7, 0]), at(6)), (
        from: at(2),
        to: at(4),
      ));
    });

    test('hours not over yet do not count as quiet', () {
      expect(quietTime(hours([5, 0, 7, 0, 0, 0]), at(3, 30)), (
        from: at(1),
        to: at(2),
      ));
    });

    test('nothing charged, or the day has just begun → null', () {
      expect(quietTime(hours([0, 0, 0]), at(3)), isNull);
      expect(quietTime(hours([4, 0, 0]), at(0, 10)), isNull);
    });
  });

  test('accruals by month: sums of the stations, the order is kept', () {
    StationAccrual accrual(int month, int share) => StationAccrual(
      number: '#$month',
      month: DateTime(2026, month),
      revenue: 100,
      opex: const [(item: 'a', amount: 10), (item: 'b', amount: 5)],
      shareBase: 85,
      rateBp: 5000,
      share: share,
    );
    final months = accrualMonths([
      accrual(11, 40),
      accrual(11, 2),
      accrual(10, 7),
    ]);
    expect(months.map((m) => m.month.month), [11, 10]);
    expect(months.first.share, 42);
    expect(months.first.revenue, 200);
    expect(months.first.opex, 30);
  });

  test('initials without the legal form; a file name without bad signs', () {
    String initials(String? name) => PartnerProfile(
      phone: '',
      stationsTotal: 0,
      ratesBp: const [],
      name: name,
    ).initials;
    expect(initials('ТОО «Энерджи Плюс»'), 'ЭП');
    expect(initials('Иванов'), 'И');
    expect(initials('  '), '');
    expect(initials(null), '');
    expect(
      const PartnerDocument(
        id: '1',
        title: 'Договор № 18/07-24',
        sizeBytes: 1,
      ).fileName,
      'Договор № 18-07-24.pdf',
    );
  });

  test('station state: disabled, then offline, then charging', () {
    expect(
      partnerStation('1', enabled: false, online: false).state,
      PartnerStationState.disabled,
    );
    expect(
      partnerStation('1', online: false).state,
      PartnerStationState.offline,
    );
    expect(partnerStation('1').state, PartnerStationState.charging);
    expect(
      partnerStation('1', connectors: const []).state,
      PartnerStationState.online,
    );
    expect(partnerStation('24').matches(' #24 '), isTrue);
    expect(partnerStation('24').matches('абая'), isTrue);
    expect(partnerStation('24').matches('сатпаева'), isFalse);
  });
}
