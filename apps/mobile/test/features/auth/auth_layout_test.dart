import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/auth_header.dart';

void main() {
  testWidgets('the footer stays above a 3-button navigation bar', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(720, 1640)
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(bottom: 96); // 48 dp bar
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: AuthLayout(
          title: 'T',
          subtitle: Text('S'),
          field: SizedBox(),
          footer: [SizedBox(key: Key('next'), height: 56)],
        ),
      ),
    );

    // Screen 820 dp, bar 48 dp: the button ends above 772.
    expect(
      tester.getBottomLeft(find.byKey(const Key('next'))).dy,
      lessThanOrEqualTo(820 - 48 - 16),
    );
  });
}
