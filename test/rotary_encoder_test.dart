import 'package:flutter_test/flutter_test.dart';
import 'package:opposed_rotary_control/src/rotary_encoder.dart';

void main() {
  const turn = RotaryEncoder.unitsPerRotation;
  const divisions = 12;
  const detent = turn ~/ divisions;

  int move(
    RotaryEncoder encoder,
    int angle, {
    int direction = 1,
    int? min,
    int? max,
  }) =>
      encoder.update(
        angle % turn,
        divisionsPerRotation: divisions,
        direction: direction,
        minValue: min,
        maxValue: max,
      );

  test('unbounded position retains integer precision over many revolutions',
      () {
    final initial = 9007199254740993;
    final encoder = RotaryEncoder(initial)..begin(0);
    for (var i = 1; i <= 120; i++) {
      expect(move(encoder, i * detent), 1);
    }
    expect(encoder.value, initial + 120);
  });

  test('both directions clamp, discard overshoot and immediately reverse', () {
    for (final direction in [1, -1]) {
      final encoder = RotaryEncoder(0)..begin(0);
      int step(int units) => move(encoder, direction * units,
          direction: direction, min: -2, max: 3);
      expect(step(5 * detent), 3);
      expect(encoder.visualDetents(divisions), 3);
      expect(step(8 * detent), 0);
      expect(encoder.visualDetents(divisions), 3);
      expect(step(7 * detent), -1);
      expect(step(3 * detent), -4);
      expect(encoder.value, -2);
      expect(step(0), 0);
      expect(encoder.visualDetents(divisions), -2);
      expect(step(detent), 1);
      expect(encoder.value, -1);
    }
  });

  test('end detent snaps to boundary; subdetent reversal moves visually', () {
    final encoder = RotaryEncoder(0)..begin(0);
    expect(move(encoder, 3 * detent ~/ 4, max: 1), 1);
    expect(encoder.visualDetents(divisions), 1);
    expect(move(encoder, detent, max: 1), 0);
    expect(encoder.visualDetents(divisions), 1);
    expect(move(encoder, detent * 3 ~/ 4, max: 1), 0);
    expect(encoder.visualDetents(divisions), .75);
  });

  test('partial bounds and fixed positions', () {
    final encoder = RotaryEncoder(0)..begin(0);
    expect(move(encoder, -2 * detent, min: 0), 0);
    expect(move(encoder, 2 * detent, min: 0), 4);
    encoder.reset(0);
    encoder.begin(0);
    expect(move(encoder, 2 * detent, max: 0), 0);
    expect(move(encoder, 0, max: 0), -2);
    encoder.reset(7);
    encoder.begin(0);
    expect(move(encoder, detent, min: 7, max: 7), 0);
    expect(move(encoder, -detent, min: 7, max: 7), 0);
    expect(encoder.value, 7);
  });

  test('external reset discards stale input and permits updated bounds', () {
    final encoder = RotaryEncoder(0)..begin(0);
    move(encoder, detent ~/ 4);
    encoder.reset(5);
    expect(move(encoder, 2 * detent, max: 6), 0);
    encoder.begin(0);
    expect(move(encoder, 2 * detent, max: 6), 1);
    expect(encoder.value, 6);
  });
}
