import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  for (final (locale, title) in const [
    (Locale('ru'), 'Введите номер телефона'),
    (Locale('kk'), 'Телефон нөмірін енгізіңіз'),
    (Locale('de'), 'Введите номер телефона'), // unsupported → ru
  ]) {
    testWidgets('device locale $locale', (tester) async {
      await pumpZeusApp(tester, repo: FakeAuthRepository(), locale: locale);
      expect(find.text(title), findsOneWidget);
    });
  }
}
