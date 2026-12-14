/// A synchronized pair of rotary controls that turn in opposite directions.
///
/// The package is deliberately domain-neutral. Its value is an integer count
/// of detents, and [OpposedRotaryControl.divisionsPerRotation] defines how many
/// detents make one complete revolution.
library;

export 'src/opposed_rotary_control.dart';
export 'src/opposed_rotary_theme.dart';
export 'src/rotary_haptics.dart';
