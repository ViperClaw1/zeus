import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('gauge: value, label, progress clamped', (tester) async {
    await pump(
      tester,
      const ZeusChargeGauge(progress: 1.7, value: '68%', label: 'Батарея'),
    );
    expect(find.text('68%'), findsOneWidget);
    expect(find.text('Батарея'), findsOneWidget);
    expect(tester.getSize(find.byType(ZeusChargeGauge)), const Size(159, 159));
  });

  testWidgets('metric tile: value, label, icon with its glow', (tester) async {
    await pump(
      tester,
      const SizedBox(
        width: 172,
        child: ZeusMetricTile(
          value: '94 кВт',
          label: 'Мощность',
          icon: ZeusIcons.metricBolt,
        ),
      ),
    );
    expect(find.text('94 кВт'), findsOneWidget);
    expect(find.text('Мощность'), findsOneWidget);
    expect(find.byType(ZeusIcon), findsNWidgets(2)); // glyph + blurred copy
  });
}
