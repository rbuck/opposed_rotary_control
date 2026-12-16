import 'dart:math' as math;

/// Integer detent tracking for a rotary input, independent of Flutter and
/// rendering. Angular samples are quantized at the input boundary, using the
/// same fixed-point representation as PrecisionDial.
class RotaryEncoder {
  RotaryEncoder(int value) : _value = value;

  static const int unitsPerRotation = 1200000;

  int _value;
  int _remainder = 0;
  int? _lastAngle;

  int get value => _value;

  /// Continuous visual position modulo one revolution. Never convert the
  /// cumulative integer position to a double.
  double visualDetents(int divisionsPerRotation) =>
      _value.remainder(divisionsPerRotation).toDouble() +
      _remainder / unitsPerRotation;

  static int sampleAngle(double radians) =>
      (radians * unitsPerRotation / (2 * math.pi)).round() % unitsPerRotation;

  void reset(int value) {
    _value = value;
    end();
  }

  void begin(int angle) {
    _remainder = 0;
    _lastAngle = angle;
  }

  void end() {
    _lastAngle = null;
    _remainder = 0;
  }

  /// Applies a new absolute angular sample. [direction] maps physical rotation
  /// to logical detents (1 for the left wheel, -1 for the right).
  ///
  /// Returned travel is an integer count of committed detents. Excess travel
  /// at a bound is discarded, including the fractional remainder.
  int update(
    int angle, {
    required int divisionsPerRotation,
    required int direction,
    int? minValue,
    int? maxValue,
  }) {
    final previous = _lastAngle;
    if (previous == null) return 0;
    _lastAngle = angle;
    var delta = angle - previous;
    if (delta > unitsPerRotation ~/ 2) {
      delta -= unitsPerRotation;
    } else if (delta < -unitsPerRotation ~/ 2) {
      delta += unitsPerRotation;
    }
    final signedDelta = delta * divisionsPerRotation * direction;
    var travel = _remainder + signedDelta;

    // Only scale a bound if it is close enough to affect this sample.
    // This avoids scaling potentially very large cumulative positions.
    if (minValue != null && travel < 0) {
      final whole = (-travel + unitsPerRotation - 1) ~/ unitsPerRotation;
      if (minValue >= _value - whole) {
        travel = math.max(travel, (minValue - _value) * unitsPerRotation);
      }
    }
    if (maxValue != null && travel > 0) {
      final whole = (travel + unitsPerRotation - 1) ~/ unitsPerRotation;
      if (maxValue <= _value + whole) {
        travel = math.min(travel, (maxValue - _value) * unitsPerRotation);
      }
    }

    // Euclidean rounding of the local travel, not the cumulative position.
    final shifted = travel + unitsPerRotation ~/ 2;
    final steps = (shifted - shifted % unitsPerRotation) ~/ unitsPerRotation;
    _value += steps;
    _remainder = travel - steps * unitsPerRotation;

    // The final reported detent is the physical end stop. Snap only when
    // travelling into it; reversing from it must allow fractional motion.
    if ((signedDelta < 0 && _value == minValue) ||
        (signedDelta > 0 && _value == maxValue)) {
      _remainder = 0;
    }
    return steps;
  }
}
