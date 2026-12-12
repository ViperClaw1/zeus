import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: ZeusTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('balance pill shows the amount; chip calls onAction', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ZeusBalancePill(
          amount: '124 434 ₸',
          actionLabel: 'Пополнить',
          onAction: () => taps++,
        ),
      ),
    );
    expect(find.text('124 434 ₸'), findsOneWidget);
    await tester.tap(find.text('Пополнить'));
    expect(taps, 1);
  });

  testWidgets('zoom control: + and − call their callbacks', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      wrap(
        ZeusZoomControl(
          onZoomIn: () => calls.add('in'),
          onZoomOut: () => calls.add('out'),
        ),
      ),
    );
    await tester.tap(find.text('+'));
    await tester.tap(find.text('−'));
    expect(calls, ['in', 'out']);
    expect(tester.getSize(find.byType(ZeusZoomControl)), const Size(28, 89));
  });

  testWidgets('round button is 48 px and tappable', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(ZeusRoundButton(icon: ZeusIcons.user, onPressed: () => taps++)),
    );
    expect(tester.getSize(find.byType(ZeusRoundButton)), const Size(48, 48));
    await tester.tap(find.byType(ZeusRoundButton));
    expect(taps, 1);
  });
}
