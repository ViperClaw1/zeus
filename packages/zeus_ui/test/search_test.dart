import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('search field: typing reports text, × clears it', (
    tester,
  ) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    final changes = <String>[];
    await tester.pumpWidget(
      wrap(
        ZeusSearchField(
          controller: text,
          hint: 'Поиск',
          onChanged: changes.add,
        ),
      ),
    );
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(changes, ['abc', '']);
    expect(text.text, isEmpty);
  });

  testWidgets('search field: tap outside drops focus (hides keyboard)', (
    tester,
  ) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await tester.pumpWidget(
      wrap(ZeusSearchField(controller: text, hint: 'Поиск', onChanged: (_) {})),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.context?.widget,
      isNot(isA<EditableText>()),
    );
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('chip taps and reports selection', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(ZeusChip(label: 'CCS2', selected: true, onTap: () => taps++)),
    );
    await tester.tap(find.text('CCS2'));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(ZeusChip)),
      isSemantics(
        isSelected: true,
        isButton: true,
        label: 'CCS2',
      ),
    );
  });
}
