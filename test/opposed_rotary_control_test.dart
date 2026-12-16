import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opposed_rotary_control/opposed_rotary_control.dart';

void main() {
  testWidgets('renders two wheels within the requested size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: OpposedRotaryControl(
              value: 0,
              width: 400,
              height: 200,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(OpposedRotaryControl),
        matching: find.byType(CustomPaint),
      ),
      findsNWidgets(2),
    );

    expect(_wheelFinder('Left rotary wheel'), findsOneWidget);
    expect(_wheelFinder('Right rotary wheel'), findsOneWidget);
  });

  testWidgets('left wheel clockwise drag advances one detent', (tester) async {
    final changes = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: OpposedRotaryControl(
              value: 0,
              width: 400,
              height: 200,
              hapticsEnabled: false,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );

    await _dragWheel(tester, 'Left rotary wheel', const Offset(35, 9));

    expect(changes, contains(1));
  });

  testWidgets('right wheel counterclockwise drag advances one detent',
      (tester) async {
    final changes = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: OpposedRotaryControl(
              value: 0,
              width: 400,
              height: 200,
              hapticsEnabled: false,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );

    await _dragWheel(tester, 'Right rotary wheel', const Offset(-35, 9));

    expect(changes, contains(1));
  });

  testWidgets(
    'left wheel reports negative detents when turned counterclockwise',
    (tester) async {
      final changes = <int>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: OpposedRotaryControl(
                value: 0,
                width: 400,
                height: 200,
                hapticsEnabled: false,
                onChanged: changes.add,
              ),
            ),
          ),
        ),
      );

      await _dragWheel(tester, 'Left rotary wheel', const Offset(-35, 9));

      expect(changes, contains(-1));
    },
  );

  testWidgets(
    'accepts an externally supplied value beyond one revolution',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: OpposedRotaryControl(
                value: -25,
                width: 400,
                height: 200,
                hapticsEnabled: false,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );

      final semantics = tester.widget<Semantics>(
        _wheelFinder('Left rotary wheel'),
      );

      expect(semantics.properties.value, '-25 detents');

      expect(
        find.descendant(
          of: find.byType(OpposedRotaryControl),
          matching: find.byType(CustomPaint),
        ),
        findsNWidgets(2),
      );

      final control = tester.widget<OpposedRotaryControl>(
        find.byType(OpposedRotaryControl),
      );

      expect(control.totalRotations, closeTo(-25 / 12, 1e-10));
      expect(control.totalDegrees, closeTo(-750, 1e-10));
    },
  );

  testWidgets('injects one haptic event for each crossed detent',
      (tester) async {
    final haptics = _RecordingRotaryHaptics();
    final changes = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: OpposedRotaryControl(
              value: 0,
              width: 400,
              height: 200,
              haptics: haptics,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );

    await _dragWheel(tester, 'Left rotary wheel', const Offset(35, 9));

    expect(changes, contains(1));
    expect(haptics.events, 1);
  });

  testWidgets('does not invoke injected haptics when disabled', (tester) async {
    final haptics = _RecordingRotaryHaptics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: OpposedRotaryControl(
              value: 0,
              width: 400,
              height: 200,
              haptics: haptics,
              hapticsEnabled: false,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    await _dragWheel(tester, 'Left rotary wheel', const Offset(35, 9));

    expect(haptics.events, 0);
  });

  testWidgets('center tap is separate from rotation', (tester) async {
    var centerTaps = 0;
    final changes = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: OpposedRotaryControl(
              value: 0,
              width: 400,
              height: 200,
              hapticsEnabled: false,
              onChanged: changes.add,
              onCenterTap: () => centerTaps++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(_wheelFinder('Left rotary wheel'));
    await tester.pump();

    expect(centerTaps, 1);
    expect(changes, isEmpty);
  });

  for (final label in ['Left rotary wheel', 'Right rotary wheel']) {
    testWidgets('$label drives shared hard stops and opposed paint angles',
        (tester) async {
      final haptics = _RecordingRotaryHaptics();
      final changes = <int>[];
      var value = 0;
      await tester.pumpWidget(MaterialApp(
        home: Center(
            child: StatefulBuilder(
          builder: (context, setState) => OpposedRotaryControl(
            value: value,
            minValue: -1,
            maxValue: 2,
            width: 400,
            height: 200,
            haptics: haptics,
            onChanged: (next) => setState(() {
              value = next;
              changes.add(next);
            }),
          ),
        )),
      ));
      final center = tester.getCenter(_wheelFinder(label));
      final sign = label == 'Left rotary wheel' ? 1 : -1;
      Offset point(double detents) {
        final angle = sign * detents * 2 * math.pi / 12 - math.pi / 2;
        return center + Offset(70 * math.cos(angle), 70 * math.sin(angle));
      }

      List<double> angles() => tester
          .widgetList<CustomPaint>(find.descendant(
            of: find.byType(OpposedRotaryControl),
            matching: find.byType(CustomPaint),
          ))
          .map((paint) => (paint.painter as dynamic).angle as double)
          .toList();

      final gesture = await tester.startGesture(point(0));
      await gesture.moveTo(point(3));
      await tester.pump();
      expect(value, 2);
      expect(changes, [1, 2]);
      expect(haptics.events, 2);
      final stopped = angles();
      expect(stopped[0], closeTo(math.pi / 3, 1e-10));
      expect(stopped[1], closeTo(-stopped[0], 1e-10));
      await gesture.moveTo(point(5));
      await tester.pump();
      expect(angles(), stopped);
      expect(haptics.events, 2);
      await gesture.moveTo(point(4));
      await tester.pump();
      expect(value, 1);
      expect(haptics.events, 3);
      await gesture.moveTo(point(1));
      await tester.pump();
      expect(value, -1);
      final lower = angles();
      await gesture.moveTo(point(0));
      await tester.pump();
      expect(angles(), lower);
      expect(haptics.events, 5);
      await gesture.moveTo(point(1));
      await tester.pump();
      expect(value, 0);
      expect(haptics.events, 6);
      await gesture.up();
    });
  }

  group('dial themes', () {
    test('built-in finishes expose distinct material and marking palettes', () {
      expect(OpposedRotaryThemes.graphite.surface, RotaryDialSurface.graphite);
      expect(
        OpposedRotaryThemes.satinChrome.surface,
        RotaryDialSurface.satinChrome,
      );
      expect(
        OpposedRotaryThemes.chrome.surface,
        RotaryDialSurface.polishedChrome,
      );
      expect(
        OpposedRotaryThemes.blackAnodized.surface,
        RotaryDialSurface.blackAnodized,
      );
      expect(OpposedRotaryThemes.gunmetal.surface, RotaryDialSurface.gunmetal);
      expect(
        OpposedRotaryThemes.chrome.majorGraduation,
        isNot(OpposedRotaryThemes.blackAnodized.majorGraduation),
      );
    });

    test('copyWith changes selected properties and preserves the rest', () {
      final custom = OpposedRotaryThemes.graphite.copyWith(
        surface: RotaryDialSurface.custom,
        majorGraduation: const Color(0xFFFF0000),
      );

      expect(custom.surface, RotaryDialSurface.custom);
      expect(custom.majorGraduation, const Color(0xFFFF0000));
      expect(
        custom.minorGraduation,
        OpposedRotaryThemes.graphite.minorGraduation,
      );
    });

    testWidgets('left and right themes can be overridden independently',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OpposedRotaryControl(
              value: 0,
              onChanged: (_) {},
              theme: OpposedRotaryThemes.graphite,
              leftTheme: OpposedRotaryThemes.satinChrome,
              rightTheme: OpposedRotaryThemes.blackAnodized,
            ),
          ),
        ),
      );

      expect(find.byType(OpposedRotaryControl), findsOneWidget);
    });
  });
}

Finder _wheelFinder(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  );
}

Future<void> _dragWheel(
  WidgetTester tester,
  String label,
  Offset movement,
) async {
  final center = tester.getCenter(_wheelFinder(label));

  await tester.dragFrom(
    center + const Offset(0, -70),
    movement,
  );

  await tester.pumpAndSettle();
}

class _RecordingRotaryHaptics implements RotaryHaptics {
  int events = 0;

  @override
  Future<void> detentCrossed() async {
    events++;
  }
}
