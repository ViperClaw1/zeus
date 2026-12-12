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
}
