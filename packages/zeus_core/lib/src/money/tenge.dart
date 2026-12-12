/// Tiyn → «124 434 ₸»: whole tenge (tiyn dropped toward zero), thousands
/// split by a no-break space so the amount never wraps.
String formatTenge(int tiyn) {
  final digits = (tiyn ~/ 100).abs().toString();
  final out = StringBuffer(tiyn <= -100 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(' ');
    out.write(digits[i]);
  }
  return '$out ₸';
}
