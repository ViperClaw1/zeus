/// Tiyn → «124 434 ₸»: whole tenge (tiyn dropped toward zero), thousands
/// split by a no-break space so the amount never wraps. [withTiyn] keeps a
/// non-zero remainder, «19,50 ₸», for prices where it matters (tariff).
String formatTenge(int tiyn, {bool withTiyn = false}) {
  final digits = (tiyn ~/ 100).abs().toString();
  final out = StringBuffer(
    tiyn <= -100 || (withTiyn && tiyn < 0) ? '-' : '',
  );
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('\u00A0');
    out.write(digits[i]);
  }
  final rest = tiyn.abs() % 100;
  if (withTiyn && rest != 0) out.write(',${rest.toString().padLeft(2, '0')}');
  return '$out\u00A0₸';
}

/// Typed «200 000,50» → 20 000 050 tiyn, without floats. Null — not an amount:
/// empty, zero, or more than two digits after the comma («1,234» is not
/// guessed to be a thousand).
int? parseTenge(String input) {
  final m = RegExp(
    r'^(\d{1,12})(?:[.,](\d{1,2}))?$',
  ).firstMatch(input.replaceAll(RegExp(r'\s'), ''));
  if (m == null) return null;
  final tiyn =
      int.parse(m[1]!) * 100 + int.parse((m[2] ?? '').padRight(2, '0'));
  return tiyn == 0 ? null : tiyn;
}
