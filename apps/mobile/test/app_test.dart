import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Locale locale) async {
    tester.platformDispatcher.localeTestValue = locale;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://test'),
          ),
        ],
        child: const ZeusApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('starts in Russian and Kazakh', (tester) async {
    for (final locale in const [Locale('ru'), Locale('kk')]) {
      await pumpApp(tester, locale);
      expect(find.text('ZEUS'), findsOneWidget);
    }
  });

  testWidgets('unsupported device locale falls back to Russian', (
    tester,
  ) async {
    await pumpApp(tester, const Locale('de'));
    final context = tester.element(find.text('ZEUS'));
    expect(Localizations.localeOf(context), const Locale('ru'));
  });
}
