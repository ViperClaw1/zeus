import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  test('formatPhone: +7 and +996 grouped, anything else untouched', () {
    expect(formatPhone('+77001234567'), '+7 700 123 45 67');
    expect(formatPhone('+996700123456'), '+996 700 123 456');
    expect(formatPhone('+7700'), '+7700');
  });

  test('parsePhone: separators and a leading 8; a wrong length → null', () {
    expect(parsePhone('+7 (700) 123-45-67'), '+77001234567');
    expect(parsePhone('8 700 123 45 67'), '+77001234567');
    expect(parsePhone('996 700 123 456'), '+996700123456');
    for (final wrong in ['', '+7 700 123', '7001234567', '+8 700 123 45 67']) {
      expect(parsePhone(wrong), isNull, reason: wrong);
    }
  });
}
