import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  test('formatTenge groups thousands and drops tiyn', () {
    String f(int tiyn) => formatTenge(tiyn).replaceAll(' ', ' ');
    expect(f(0), '0 ₸');
    expect(f(99), '0 ₸');
    expect(f(10000), '100 ₸');
    expect(f(12443499), '124 434 ₸');
    expect(f(100000000), '1 000 000 ₸');
    expect(f(-150000), '-1 500 ₸');
  });

  test('withTiyn keeps a non-zero remainder', () {
    String f(int tiyn) =>
        formatTenge(tiyn, withTiyn: true).replaceAll('\u00A0', ' ');
    expect(f(1900), '19 ₸');
    expect(f(1950), '19,50 ₸');
    expect(f(1905), '19,05 ₸');
  });

  test('a negative amount below one tenge keeps its sign with tiyn', () {
    expect(formatTenge(-50, withTiyn: true), '-0,50\u00A0₸');
    expect(formatTenge(-50), '0\u00A0₸');
  });

  test('typed amount → tiyn; a doubtful one is not guessed', () {
    expect(parseTenge('200 000,50'), 20000050);
    expect(parseTenge('200\u00A0000.5'), 20000050);
    expect(parseTenge('19,05'), 1905);
    expect(parseTenge('0,01'), 1);
    for (final bad in ['', '0', '0,00', '1,234', '-5', ',5', '1,', 'abc']) {
      expect(parseTenge(bad), isNull, reason: bad);
    }
  });
}
