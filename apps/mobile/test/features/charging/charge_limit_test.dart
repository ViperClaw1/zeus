import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';

void main() {
  const price = 1950; // 19,50 ₸ per kWh

  test('hold: the sum itself, or kWh × tariff rounded up to a tiyn', () {
    expect(holdFor((unit: LimitUnit.money, value: 100000), price), 100000);
    expect(holdFor((unit: LimitUnit.energy, value: 10000), price), 19500);
    // 1 001 Wh × 19,50 ₸ = 1951,95 tiyn → 1952.
    expect(holdFor((unit: LimitUnit.energy, value: 1001), price), 1952);
  });

  test('Wh for a sum, rounded down', () {
    expect(whFor(100000, price), 51282); // 1 000 ₸ ≈ 51 kWh
    expect(whFor(100000, 0), 0);
  });

  test('limit errors', () {
    LimitError? check(LimitUnit u, int v, int? balance) =>
        limitError((unit: u, value: v), price, balance);
    expect(check(LimitUnit.money, 100000, 5000), LimitError.lowBalance);
    expect(check(LimitUnit.money, 9999, 500000), LimitError.tooSmall);
    expect(check(LimitUnit.energy, 999, 500000), LimitError.tooSmall);
    expect(check(LimitUnit.money, 600000, 500000), LimitError.overBalance);
    expect(check(LimitUnit.energy, 40000, 50000), LimitError.overBalance);
    expect(check(LimitUnit.money, 10000, 10000), isNull);
    expect(check(LimitUnit.energy, 1000, null), isNull);
  });

  test('request sends exactly one limit field', () {
    Map<String, dynamic> json(LimitUnit u) =>
        startRequest('c1', (unit: u, value: 20000)).toJson();
    expect(json(LimitUnit.money), {
      'connectorId': 'c1',
      'limit': {'amount': 20000},
    });
    expect(json(LimitUnit.energy)['limit'], {'energyWh': 20000});
  });
}
