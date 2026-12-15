import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: ZeusTheme.light(),
    home: Scaffold(body: child),
  );

  testWidgets('tap calls onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(ZeusButton(label: 'Далее', onPressed: () => taps++)),
    );
    await tester.tap(find.text('Далее'));
    expect(taps, 1);
  });

  testWidgets('sizes: large 52 px, medium 42 px (478:4227)', (tester) async {
    for (final (size, height) in [
      (ZeusButtonSize.large, 52.0),
      (ZeusButtonSize.medium, 42.0),
    ]) {
      await tester.pumpWidget(
        wrap(ZeusButton(label: 'Чат', size: size, onPressed: () {})),
      );
      expect(tester.getSize(find.byType(FilledButton)).height, height);
    }
  });

  testWidgets('loading shows spinner and ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(ZeusButton(label: 'Далее', onPressed: () => taps++, loading: true)),
    );
    expect(find.text('Далее'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
  });

  testWidgets('ErrorView shows retry only with a callback', (tester) async {
    await tester.pumpWidget(wrap(const ErrorView(message: 'Нет сети')));
    expect(find.byType(ZeusButton), findsNothing);

    var retries = 0;
    await tester.pumpWidget(
      wrap(
        ErrorView(
          message: 'Нет сети',
          retryLabel: 'Повторить',
          onRetry: () => retries++,
        ),
      ),
    );
    await tester.tap(find.text('Повторить'));
    expect(retries, 1);
  });
}
