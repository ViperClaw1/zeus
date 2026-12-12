import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: ZeusTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('ZeusPageDots: current page is the wide bar', (tester) async {
    await tester.pumpWidget(wrap(const ZeusPageDots(count: 3, index: 1)));
    await tester.pumpAndSettle();
    final widths = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((c) => tester.getSize(find.byWidget(c)).width)
        .toList();
    expect(widths, [6, 53 + 8, 6 + 8], reason: 'size includes the 8 px gap');
  });

  testWidgets('ZeusButton light: label, trailing icon, tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ZeusButton(
          label: 'Пропустить',
          type: ZeusButtonType.light,
          trailing: const ZeusIcon(ZeusIcons.arrowRight),
          onPressed: () => taps++,
        ),
      ),
    );
    final style = tester.widget<FilledButton>(find.byType(FilledButton)).style;
    expect(
      style?.backgroundColor?.resolve(const {}),
      ZeusColors.surfaceCard,
    );
    expect(find.byType(ZeusIcon), findsOneWidget);
    await tester.tap(find.text('Пропустить'));
    expect(taps, 1);
  });

  testWidgets('ZeusButton outline: white with a grey border', (tester) async {
    await tester.pumpWidget(
      wrap(
        ZeusButton(
          label: 'Отмена',
          type: ZeusButtonType.outline,
          onPressed: () {},
        ),
      ),
    );
    final style = tester.widget<FilledButton>(find.byType(FilledButton)).style;
    final shape = style!.shape!.resolve(const {})! as RoundedRectangleBorder;
    expect(shape.side.color, ZeusColors.borderDefault);
    expect(
      style.backgroundColor?.resolve(const {}),
      ZeusColors.surfaceCard,
    );
  });

  testWidgets('ZeusMapPin shows its label', (tester) async {
    await tester.pumpWidget(wrap(const ZeusMapPin(label: '2/4 • 120 кВт')));
    expect(find.text('2/4 • 120 кВт'), findsOneWidget);
  });

  testWidgets('ZeusNavCard: texts and tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ZeusNavCard(
          icon: const ZeusIcon(ZeusIcons.bolt),
          title: 'Ближайшая станция',
          subtitle: '500 м',
          onTap: () => taps++,
        ),
      ),
    );
    expect(find.text('500 м'), findsOneWidget);
    await tester.tap(find.text('Ближайшая станция'));
    expect(taps, 1);
  });

  testWidgets('ZeusLogo has a label for screen readers', (tester) async {
    await tester.pumpWidget(wrap(const ZeusLogo()));
    expect(find.bySemanticsLabel('ZEUS ENERGY'), findsOneWidget);
  });
}
