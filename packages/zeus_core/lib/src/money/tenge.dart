/// Tiyn → «124 434 ₸»: whole tenge (tiyn dropped toward zero), thousands
/// split by a no-break space so the amount never wraps. [withTiyn] keeps a
/// non-zero remainder, «19,50 ₸», for prices where it matters (tariff).
String formatTenge(int tiyn, {bool withTiyn = false}) {
  final digits = (tiyn ~/ 100).abs().toString();
  final out = StringBuffer(tiyn <= -100 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('\u00A0');
    out.write(digits[i]);
  }
  final rest = tiyn.abs() % 100;
  if (withTiyn && rest != 0) out.write(',${rest.toString().padLeft(2, '0')}');
  return '$out\u00A0₸';
}
