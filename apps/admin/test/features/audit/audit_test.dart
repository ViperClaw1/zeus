import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/audit/data/audit_repository.dart';
import 'package:zeus_admin/features/audit/domain/audit.dart';
import 'package:zeus_admin/features/audit/presentation/audit_controller.dart';
import 'package:zeus_admin/features/audit/presentation/widgets/audit_row.dart';
import 'package:zeus_core/zeus_core.dart';

import 'fake_audit.dart';

void main() {
  test('changes: only what differs, one nested level, money in tenge', () {
    final e = anEntry(
      action: 'station.update',
      before: const {
        'name': 'Манаса',
        'enabled': true,
        'tariff': {'pricePerKwh': 1900, 'idleFeePerMinute': null},
      },
      after: const {
        'name': 'Манаса',
        'enabled': false,
        'tariff': {'pricePerKwh': 1950, 'idleFeePerMinute': 2000},
        'barrierPhones': ['+77001234567'],
      },
    );
    expect(
      auditChanges(e),
      'enabled: true → false\n'
      'tariff.pricePerKwh: 19\u00A0₸ → 19,50\u00A0₸\n'
      'tariff.idleFeePerMinute: — → 20\u00A0₸\n'
      'barrierPhones: — → +77001234567',
    );
    expect(anEntry(before: null, after: null).changes, isEmpty);
  });

  test('controller: a new filter reloads, more() appends, a failure keeps '
      'the pages', () async {
    final audit = FakeAudit([
      for (var i = 0; i < 3; i++) anEntry(id: 'a$i'),
    ]);
    final c = ProviderContainer(
      overrides: [auditRepositoryProvider.overrideWithValue(audit)],
    );
    addTearDown(c.dispose);
    final sub = c.listen(auditProvider, (_, _) {});
    addTearDown(sub.close);

    expect((await c.read(auditProvider.future)).items, hasLength(2));
    await c.read(auditProvider.notifier).more();
    final page = c.read(auditProvider).value!;
    expect([for (final e in page.items) e.id], ['a0', 'a1', 'a2']);
    expect(page.next, isNull);

    c.read(auditFilterProvider.notifier).state = const AuditFilter(
      group: 'user',
    );
    expect((await c.read(auditProvider.future)).items, isEmpty);
    expect(audit.calls.last, 'user null null null null null');

    audit.failure = const NetworkFailure();
    c.read(auditFilterProvider.notifier).state = const AuditFilter();
    await expectLater(c.read(auditProvider.future), throwsA(isA<AppFailure>()));
  });
}
