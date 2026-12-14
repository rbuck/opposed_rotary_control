import 'dart:math' as math;

/// Small, pure helpers shared by gesture handling and tests.
abstract final class RotaryMath {
  static const double fullTurnRadians = math.pi * 2.0;

  /// Returns the shortest signed angular difference in the range [-pi, pi].
  static double shortestAngleDelta(double from, double to) {
    var delta = to - from;
    while (delta > math.pi) {
      delta -= fullTurnRadians;
    }
    while (delta < -math.pi) {
      delta += fullTurnRadians;
    }
    return delta;
  }

  /// Converts radians moved into detents moved for a given revolution fidelity.
  static double detentsForAngle(double radians, int divisionsPerRotation) {
    RangeError.checkValueInInterval(divisionsPerRotation, 1, 360);
    return radians / fullTurnRadians * divisionsPerRotation;
  }

  /// Converts a signed detent position into its cumulative angle.
  ///
  /// Unlike a rendered wheel angle, this value is intentionally unbounded:
  /// positive and negative complete revolutions remain represented.
  static double angleForDetents(double detents, int divisionsPerRotation) {
    RangeError.checkValueInInterval(divisionsPerRotation, 1, 360);
    return detents / divisionsPerRotation * fullTurnRadians;
  }

  /// Converts a signed detent position into an equivalent angle for painting.
  ///
  /// Only the visual angle is wrapped. The caller's cumulative detent position
  /// remains unchanged and can continue increasing or decreasing indefinitely.
  static double visualAngleForDetents(
    double detents,
    int divisionsPerRotation,
  ) {
    RangeError.checkValueInInterval(divisionsPerRotation, 1, 360);
    final remainder = detents.remainder(divisionsPerRotation);
    return remainder / divisionsPerRotation * fullTurnRadians;
  }
}
