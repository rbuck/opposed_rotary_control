import 'package:flutter/services.dart';

/// Receives one callback for every committed detent crossing.
///
/// Implementations may forward this event to platform haptics, a test recorder,
/// or another application-approved feedback mechanism.
abstract interface class RotaryHaptics {
  /// Emits feedback for one crossed detent.
  Future<void> detentCrossed();
}

/// Uses Flutter's platform selection-click haptic.
///
/// This is the default implementation used by the rotary control widget.
class PlatformRotaryHaptics implements RotaryHaptics {
  /// Creates the default platform-backed haptic implementation.
  const PlatformRotaryHaptics();

  @override
  Future<void> detentCrossed() => HapticFeedback.selectionClick();
}
