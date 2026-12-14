/// Contract `Phone` for display: «+77001234567» → «+7 700 123 45 67»,
/// «+996700123456» → «+996 700 123 456»; anything else as is.
String formatPhone(String p) {
  final kz = RegExp(r'^\+7(\d{3})(\d{3})(\d{2})(\d{2})$').firstMatch(p);
  if (kz != null) return '+7 ${kz[1]} ${kz[2]} ${kz[3]} ${kz[4]}';
  final kg = RegExp(r'^\+996(\d{3})(\d{3})(\d{3})$').firstMatch(p);
  if (kg != null) return '+996 ${kg[1]} ${kg[2]} ${kg[3]}';
  return p;
}
