import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trio_switch/trio_switch.dart';

Widget buildTestWidget({
  required int value,
  ValueChanged<int>? onChanged,
  List<Widget>? icons,
  bool disabled = false,
}) {
  return MaterialApp(
    home: Scaffold(
      body: TrioSwitch(
        value: value,
        onChanged: onChanged ?? (_) {},
        icons: icons ??
            const [
              Icon(Icons.close),
              Icon(Icons.remove),
              Icon(Icons.check),
            ],
        disabled: disabled,
      ),
    ),
  );
}

void main() {
  group('TrioSwitch', () {
    testWidgets('renders correctly with initial value 0', (tester) async {
      await tester.pumpWidget(buildTestWidget(value: 0));

      expect(find.byType(TrioSwitch), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byIcon(Icons.remove), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('renders correctly with initial value 1', (tester) async {
      await tester.pumpWidget(buildTestWidget(value: 1));

      expect(find.byType(TrioSwitch), findsOneWidget);
    });

    testWidgets('renders correctly with initial value 2', (tester) async {
      await tester.pumpWidget(buildTestWidget(value: 2));

      expect(find.byType(TrioSwitch), findsOneWidget);
    });

    testWidgets('tapping a different segment calls onChanged with correct index',
        (tester) async {
      int? changedValue;

      await tester.pumpWidget(buildTestWidget(
        value: 0,
        onChanged: (v) => changedValue = v,
      ));

      // Tap the third segment (index 2) — rightmost area
      final switchFinder = find.byType(TrioSwitch);
      final switchSize = tester.getSize(switchFinder);
      final switchTopLeft = tester.getTopLeft(switchFinder);

      // Tap at 5/6 of width to hit the third segment
      await tester.tapAt(
        switchTopLeft + Offset(switchSize.width * 5 / 6, switchSize.height / 2),
      );
      await tester.pump();

      expect(changedValue, 2);
    });

    testWidgets('tapping the already-selected segment does NOT call onChanged',
        (tester) async {
      int callCount = 0;

      await tester.pumpWidget(buildTestWidget(
        value: 0,
        onChanged: (_) => callCount++,
      ));

      // Tap the first segment (already selected, index 0)
      final switchFinder = find.byType(TrioSwitch);
      final switchSize = tester.getSize(switchFinder);
      final switchTopLeft = tester.getTopLeft(switchFinder);

      await tester.tapAt(
        switchTopLeft + Offset(switchSize.width * 1 / 6, switchSize.height / 2),
      );
      await tester.pump();

      expect(callCount, 0);
    });

    testWidgets('disabled state prevents onChanged from firing', (tester) async {
      int callCount = 0;

      await tester.pumpWidget(buildTestWidget(
        value: 0,
        onChanged: (_) => callCount++,
        disabled: true,
      ));

      // Try tapping the third segment
      final switchFinder = find.byType(TrioSwitch);
      final switchSize = tester.getSize(switchFinder);
      final switchTopLeft = tester.getTopLeft(switchFinder);

      await tester.tapAt(
        switchTopLeft + Offset(switchSize.width * 5 / 6, switchSize.height / 2),
      );
      await tester.pump();

      expect(callCount, 0);
    });

    test('assertion fails with icons list of length 2', () {
      expect(
        () => TrioSwitch(
          value: 0,
          onChanged: (_) {},
          icons: const [Icon(Icons.close), Icon(Icons.check)],
        ),
        throwsAssertionError,
      );
    });

    test('assertion fails with icons list of length 4', () {
      expect(
        () => TrioSwitch(
          value: 0,
          onChanged: (_) {},
          icons: const [
            Icon(Icons.close),
            Icon(Icons.remove),
            Icon(Icons.check),
            Icon(Icons.star),
          ],
        ),
        throwsAssertionError,
      );
    });

    test('assertion fails with value outside 0-2 range', () {
      expect(
        () => TrioSwitch(
          value: 3,
          onChanged: (_) {},
          icons: const [
            Icon(Icons.close),
            Icon(Icons.remove),
            Icon(Icons.check),
          ],
        ),
        throwsAssertionError,
      );

      expect(
        () => TrioSwitch(
          value: -1,
          onChanged: (_) {},
          icons: const [
            Icon(Icons.close),
            Icon(Icons.remove),
            Icon(Icons.check),
          ],
        ),
        throwsAssertionError,
      );
    });
  });
}
