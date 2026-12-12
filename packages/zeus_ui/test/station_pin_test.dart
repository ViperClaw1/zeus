import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('detailed pin: label, pill + tail + point', (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZeusStationPin.detailed(
          status: ZeusPinStatus.busy,
          label: '4/4 • занята',
        ),
      ),
    );
    expect(find.text('4/4 • занята'), findsOneWidget);
    expect(find.byType(ZeusBolt), findsOneWidget);
  });

  testWidgets('compact pin is a 34 px circle, cluster 48 px', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZeusStationPin.compact(status: ZeusPinStatus.offline),
            ZeusClusterPin(count: '12', caption: 'станций'),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(ZeusStationPin)),
      const Size(34, 34),
    );
    expect(tester.getSize(find.byType(ZeusClusterPin)), const Size(48, 48));
    expect(find.text('12'), findsOneWidget);
  });
}
