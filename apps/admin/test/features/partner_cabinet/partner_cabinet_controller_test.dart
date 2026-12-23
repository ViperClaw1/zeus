import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/partner_cabinet/data/partner_cabinet_repository.dart';
import 'package:zeus_admin/features/partner_cabinet/domain/partner_cabinet.dart';
import 'package:zeus_admin/features/partner_cabinet/presentation/partner_cabinet_controller.dart';
import 'package:zeus_core/zeus_core.dart';

import 'fake_partner_cabinet.dart';

void main() {
  test(
    'loads by partner and period; a new period reloads; failures pass',
    () async {
      final fake = FakePartnerCabinet();
      final c = ProviderContainer(
        overrides: [partnerCabinetRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(c.dispose);
      final sub = c.listen(partnerCabinetProvider('p1'), (_, _) {});
      addTearDown(sub.close);

      final first = await c.read(partnerCabinetProvider('p1').future);
      expect(first.summary.closedMonth, '2026-11');
      expect(first.stations, hasLength(2));

      c.read(cabinetPeriodProvider.notifier).state = CabinetPeriod.month;
      await c.read(partnerCabinetProvider('p1').future);
      expect(fake.calls, ['p1 day', 'p1 month']);

      fake.failure = const NetworkFailure();
      c.read(cabinetPeriodProvider.notifier).state = CabinetPeriod.week;
      await expectLater(
        c.read(partnerCabinetProvider('p1').future),
        throwsA(isA<NetworkFailure>()),
      );
    },
  );
}
