import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:opposed_rotary_control/src/rotary_math.dart';

void main() {
  group('RotaryMath', () {
    test('normalizes a wraparound from just below +pi to just above -pi', () {
      final delta = RotaryMath.shortestAngleDelta(
        math.pi - 0.1,
        -math.pi + 0.1,
      );

      expect(delta, closeTo(0.2, 1e-10));
    });

    test('normalizes a wraparound in the opposite direction', () {
      final delta = RotaryMath.shortestAngleDelta(
        -math.pi + 0.1,
        math.pi - 0.1,
      );

      expect(delta, closeTo(-0.2, 1e-10));
    });

    test('converts one twelfth of a turn to one detent', () {
      expect(
        RotaryMath.detentsForAngle(math.pi / 6, 12),
        closeTo(1, 1e-10),
      );
    });

    test('converts positive and negative detents to cumulative angles', () {
      expect(RotaryMath.angleForDetents(1, 12), closeTo(math.pi / 6, 1e-10));
      expect(RotaryMath.angleForDetents(-1, 12), closeTo(-math.pi / 6, 1e-10));
      expect(RotaryMath.angleForDetents(24, 12), closeTo(4 * math.pi, 1e-10));
      expect(RotaryMath.angleForDetents(-24, 12), closeTo(-4 * math.pi, 1e-10));
    });

    test('wraps only the visual angle, preserving signed full rotations', () {
      expect(RotaryMath.visualAngleForDetents(24, 12), closeTo(0, 1e-10));
      expect(RotaryMath.visualAngleForDetents(-24, 12), closeTo(0, 1e-10));
      expect(
        RotaryMath.visualAngleForDetents(25, 12),
        closeTo(math.pi / 6, 1e-10),
      );
      expect(
        RotaryMath.visualAngleForDetents(-25, 12),
        closeTo(-math.pi / 6, 1e-10),
      );
      expect(
        RotaryMath.visualAngleForDetents(-1, 12),
        closeTo(-math.pi / 6, 1e-10),
      );
    });

    test('supports reversing direction across zero without losing position',
        () {
      var detents = 0;
      detents += 18;
      detents -= 30;
      expect(detents, -12);
      detents += 5;
      expect(detents, -7);
      expect(
        RotaryMath.angleForDetents(detents.toDouble(), 12),
        closeTo(-7 * math.pi / 6, 1e-10),
      );
    });

    test('supports a full range of configured division counts', () {
      expect(RotaryMath.detentsForAngle(math.pi, 24), closeTo(12, 1e-10));
      expect(RotaryMath.angleForDetents(1, 36), closeTo(math.pi / 18, 1e-10));
    });
  });
}
