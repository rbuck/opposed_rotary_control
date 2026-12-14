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
