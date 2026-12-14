import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  test('formatPhone: +7 and +996 grouped, anything else untouched', () {
    expect(formatPhone('+77001234567'), '+7 700 123 45 67');
    expect(formatPhone('+996700123456'), '+996 700 123 456');
    expect(formatPhone('+7700'), '+7700');
  });
}
