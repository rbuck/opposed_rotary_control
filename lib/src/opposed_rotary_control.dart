import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:async';

import 'opposed_rotary_theme.dart';
import 'rotary_math.dart';
import 'rotary_haptics.dart';

/// A pair of rotary wheels mechanically coupled to turn in opposite directions.
///
/// [value] is the signed, cumulative detent count. It is not a bounded slider
/// value: it may increase or decrease indefinitely. One complete revolution is
/// [divisionsPerRotation] detents. The left wheel turns clockwise as [value]
/// increases; the right wheel turns counterclockwise by the same amount.
///
/// The parent owns the authoritative value. [onChanged] is called once for
/// every detent crossed, including multiple callbacks when a fast gesture
/// crosses several divisions. A wheel only starts tracking a drag when the
/// pointer begins inside its circular face.
class OpposedRotaryControl extends StatefulWidget {
  const OpposedRotaryControl({
    required this.value,
    required this.onChanged,
    this.divisionsPerRotation = 12,
    this.width,
    this.height,
    this.wheelGap = 12,
    this.hapticsEnabled = true,
    this.haptics = const PlatformRotaryHaptics(),
    this.enabled = true,
    this.onCenterTap,
    this.theme = OpposedRotaryThemes.graphite,
    this.leftTheme,
    this.rightTheme,
    this.leftSemanticLabel = 'Left rotary wheel',
    this.rightSemanticLabel = 'Right rotary wheel',
    super.key,
  })  : assert(divisionsPerRotation > 0),
        assert(divisionsPerRotation <= 360),
        assert(width == null || width > 0),
        assert(height == null || height > 0),
        assert(wheelGap >= 0);

  /// Signed cumulative number of detents from the zero position.
  ///
  /// This value is deliberately unbounded in both directions. For example,
  /// with 12 divisions per rotation, `24` represents two positive rotations
  /// and `-24` represents two negative rotations. Rendering wraps the visual
  /// angle only; this value is never reduced modulo [divisionsPerRotation].
  final int value;

  /// Signed cumulative number of complete and partial revolutions.
  double get totalRotations => value / divisionsPerRotation;

  /// Signed cumulative rotation in degrees.
  double get totalDegrees => totalRotations * 360.0;

  /// Called once for each detent crossed. The supplied value is cumulative.
  final ValueChanged<int> onChanged;

  /// Number of detents in one complete 360-degree revolution.
  ///
  /// Defaults to 12. This is the only rotational fidelity setting; the widget
  /// does not know about stops, units, or any application-specific domain.
  final int divisionsPerRotation;

  /// Optional requested overall width. If omitted, available width is used up
  /// to the widget's preferred width.
  final double? width;

  /// Optional requested overall height. If omitted, available height is used
  /// up to the widget's preferred height.
  final double? height;

  /// Space between the two wheels.
  final double wheelGap;

  /// Whether feedback is emitted for each crossed detent.
  ///
  /// Defaults to true. Set false to disable feedback regardless of the
  /// configured [haptics] implementation.
  final bool hapticsEnabled;

  /// Feedback implementation used when [hapticsEnabled] is true.
  ///
  /// Defaults to [PlatformRotaryHaptics]. Applications can inject an
  /// alternative implementation for user preferences, accessibility, or
  /// deterministic testing.
  final RotaryHaptics haptics;

  /// Whether pointer interaction is enabled.
  final bool enabled;

  /// Optional callback for tapping the recessed center of either wheel.
  final VoidCallback? onCenterTap;

  /// Rendering palette. Defaults to the graphite instrument appearance.
  final OpposedRotaryTheme theme;

  /// Optional left-wheel override. Defaults to [theme].
  final OpposedRotaryTheme? leftTheme;

  /// Optional right-wheel override. Defaults to [theme].
  final OpposedRotaryTheme? rightTheme;

  /// Accessibility label for the left wheel.
  final String leftSemanticLabel;

  /// Accessibility label for the right wheel.
  final String rightSemanticLabel;

  @override
  State<OpposedRotaryControl> createState() => _OpposedRotaryControlState();
}

class _OpposedRotaryControlState extends State<OpposedRotaryControl> {
  late double _continuousDetents;
  late int _reportedValue;
  int? _activeWheel;
  double? _lastPointerAngle;
  bool _trackingPointer = false;

  @override
  void initState() {
    super.initState();
    _continuousDetents = widget.value.toDouble();
    _reportedValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant OpposedRotaryControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      // Do not reset the fractional drag position in response to the parent's
      // echo of a value that this gesture has just reported.
      if (widget.value != _reportedValue || !_trackingPointer) {
        _continuousDetents = widget.value.toDouble();
      }
      _reportedValue = widget.value;
    }
  }

  void _beginDrag(int wheel, Offset localPosition, double diameter) {
    if (!widget.enabled) return;
    final center = Offset(diameter / 2, diameter / 2);
    if ((localPosition - center).distance > diameter / 2) return;

    // The very center has no useful polar angle. It remains available for the
    // separate center-tap action.
    if ((localPosition - center).distance < diameter * 0.075) return;

    _activeWheel = wheel;
    _lastPointerAngle = math.atan2(
      localPosition.dy - center.dy,
      localPosition.dx - center.dx,
    );
    _trackingPointer = true;
  }

  void _updateDrag(int wheel, Offset localPosition, double diameter) {
    if (!widget.enabled || !_trackingPointer || _activeWheel != wheel) return;
    final center = Offset(diameter / 2, diameter / 2);
    final currentAngle = math.atan2(
      localPosition.dy - center.dy,
      localPosition.dx - center.dx,
    );
    final previousAngle = _lastPointerAngle;
    if (previousAngle == null) return;

    final angularDelta = RotaryMath.shortestAngleDelta(
      previousAngle,
      currentAngle,
    );
    _lastPointerAngle = currentAngle;

    // Wheel 0 maps clockwise motion to positive detents. Wheel 1 is coupled in
    // the opposite direction, so counterclockwise motion maps to positive.
    final couplingSign = wheel == 0 ? 1.0 : -1.0;
    final detentDelta = RotaryMath.detentsForAngle(
          angularDelta,
          widget.divisionsPerRotation,
        ) *
        couplingSign;

    if (detentDelta == 0) return;
    setState(() {
      _continuousDetents += detentDelta;
    });
    _reportCrossedDetents();
  }

  void _reportCrossedDetents() {
    final nextValue = _continuousDetents.round();
    if (nextValue == _reportedValue) return;

    final direction = nextValue > _reportedValue ? 1 : -1;
    while (_reportedValue != nextValue) {
      _reportedValue += direction;
      if (widget.hapticsEnabled) {
        // Feedback is tied to committed detent crossings, never raw pointer
        // updates. Do not block gesture processing on the platform channel.
        unawaited(widget.haptics.detentCrossed());
      }
      widget.onChanged(_reportedValue);
    }
  }

  void _endDrag() {
    if (!_trackingPointer) return;
    setState(() {
      _continuousDetents = _reportedValue.toDouble();
      _trackingPointer = false;
      _activeWheel = null;
      _lastPointerAngle = null;
    });
  }

  void _tapCenter(Offset localPosition, double diameter) {
    if (!widget.enabled || widget.onCenterTap == null) return;
    final center = Offset(diameter / 2, diameter / 2);
    if ((localPosition - center).distance <= diameter * 0.19) {
      widget.onCenterTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final preferredWidth = widget.width ?? 360.0;
        final preferredHeight = widget.height ?? 180.0;
        final width = constraints.constrainWidth(
          constraints.hasBoundedWidth
              ? math.min(preferredWidth, constraints.maxWidth).toDouble()
              : preferredWidth,
        );
        final height = constraints.constrainHeight(
          constraints.hasBoundedHeight
              ? math.min(preferredHeight, constraints.maxHeight).toDouble()
              : preferredHeight,
        );
        final double availableDiameter = math
            .min(
              height,
              (width - widget.wheelGap) / 2,
            )
            .toDouble();
        if (availableDiameter <= 0) return const SizedBox.shrink();

        final diameter = availableDiameter;
        // Keep the cumulative signed detent count as the source of truth, but
        // wrap the paint angle to avoid needlessly large canvas rotations.
        final leftAngle = RotaryMath.visualAngleForDetents(
          _continuousDetents,
          widget.divisionsPerRotation,
        );
        final rightAngle = -leftAngle;

        return SizedBox(
          width: width,
          height: height,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RotaryWheel(
                  diameter: diameter,
                  angle: leftAngle,
                  divisionsPerRotation: widget.divisionsPerRotation,
                  theme: widget.leftTheme ?? widget.theme,
                  semanticLabel: widget.leftSemanticLabel,
                  semanticValue: '${widget.value} detents',
                  enabled: widget.enabled,
                  onPanStart: (position) => _beginDrag(0, position, diameter),
                  onPanUpdate: (position) => _updateDrag(0, position, diameter),
                  onPanEnd: _endDrag,
                  onTapUp: (position) => _tapCenter(position, diameter),
                ),
                SizedBox(width: widget.wheelGap),
                _RotaryWheel(
                  diameter: diameter,
                  angle: rightAngle,
                  divisionsPerRotation: widget.divisionsPerRotation,
                  theme: widget.rightTheme ?? widget.theme,
                  semanticLabel: widget.rightSemanticLabel,
                  semanticValue: '${widget.value} detents',
                  enabled: widget.enabled,
                  onPanStart: (position) => _beginDrag(1, position, diameter),
                  onPanUpdate: (position) => _updateDrag(1, position, diameter),
                  onPanEnd: _endDrag,
                  onTapUp: (position) => _tapCenter(position, diameter),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RotaryWheel extends StatelessWidget {
  const _RotaryWheel({
    required this.diameter,
    required this.angle,
    required this.divisionsPerRotation,
    required this.theme,
    required this.semanticLabel,
    required this.semanticValue,
    required this.enabled,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.onTapUp,
  });

  final double diameter;
  final double angle;
  final int divisionsPerRotation;
  final OpposedRotaryTheme theme;
  final String semanticLabel;
  final String semanticValue;
  final bool enabled;
  final ValueChanged<Offset> onPanStart;
  final ValueChanged<Offset> onPanUpdate;
  final VoidCallback onPanEnd;
  final ValueChanged<Offset> onTapUp;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      value: semanticValue,
      hint: enabled
          ? 'Drag around the dial to rotate. The paired dial turns oppositely.'
          : 'Rotary control disabled',
      child: SizedBox.square(
        dimension: diameter,
        child: ClipOval(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onPanStart:
                enabled ? (details) => onPanStart(details.localPosition) : null,
            onPanUpdate: enabled
                ? (details) => onPanUpdate(details.localPosition)
                : null,
            onPanEnd: enabled ? (_) => onPanEnd() : null,
            onPanCancel: enabled ? onPanEnd : null,
            onTapUp:
                enabled ? (details) => onTapUp(details.localPosition) : null,
            child: CustomPaint(
              painter: _RotaryFacePainter(
                angle: angle,
                divisionsPerRotation: divisionsPerRotation,
                theme: theme,
                enabled: enabled,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _RotaryFacePainter extends CustomPainter {
  const _RotaryFacePainter({
    required this.angle,
    required this.divisionsPerRotation,
    required this.theme,
    required this.enabled,
  });

  final double angle;
  final int divisionsPerRotation;
  final OpposedRotaryTheme theme;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) / 2).toDouble();
    if (radius <= 0) return;

    // Cast shadow and the stepped, machined outer rim.
    canvas.drawCircle(
      center.translate(0, radius * 0.018),
      radius * 0.985,
      Paint()..color = theme.shadow,
    );
    canvas.drawCircle(
      center,
      radius * 0.985,
      Paint()
        ..shader = _rimGradient().createShader(
          Rect.fromCircle(center: center, radius: radius),
        ),
    );
    canvas.drawCircle(
      center,
      radius * 0.925,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.012
        ..color = theme.bevelHighlight.withValues(alpha: 0.55),
    );

    // Brushed finishes receive fine, low-contrast radial grain. The grain is
    // clipped to the rim so it cannot contaminate the face or surrounding UI.
    if (theme.surface == RotaryDialSurface.satinChrome) {
      canvas.save();
      canvas.clipPath(Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: center, radius: radius * 0.98))
        ..addOval(Rect.fromCircle(center: center, radius: radius * 0.925)));
      final grainPaint = Paint()
        ..color = theme.bevelHighlight.withValues(alpha: 0.12)
        ..strokeWidth = math.max(0.35, radius * 0.0015).toDouble();
      for (var index = 0; index < 240; index++) {
        final theta = index / 240 * RotaryMath.fullTurnRadians;
        canvas.drawLine(
          _pointOnCircle(center, radius * 0.928, theta),
          _pointOnCircle(center, radius * 0.978, theta),
          grainPaint,
        );
      }
      canvas.restore();
    }

    // Fine knurling around the outer circumference. The grooves are part of
    // the stationary machined rim, while the face and its graduations rotate.
    final knurlPaint = Paint()
      ..color = theme.engraving.withValues(alpha: 0.8)
      ..strokeWidth = math.max(0.65, radius * 0.009).toDouble()
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 96; index++) {
      final theta = index / 96 * RotaryMath.fullTurnRadians;
      final inner = radius * 0.94;
      final outer = radius * (index.isEven ? 0.982 : 0.969);
      canvas.drawLine(
        _pointOnCircle(center, inner, theta),
        _pointOnCircle(center, outer, theta),
        knurlPaint,
      );
    }

    // Rotating face disc.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawCircle(
      center,
      radius * 0.905,
      Paint()
        ..shader = _faceGradient().createShader(
          Rect.fromCircle(center: center, radius: radius * 0.905),
        ),
    );

    // One-degree face graduations. The divisions-per-rotation marks are
    // emphasized; intermediate degree marks remain deliberately restrained.
    final minorPaint = Paint()
      ..color = theme.minorGraduation.withValues(alpha: 0.62)
      ..strokeWidth = math.max(0.55, radius * 0.006).toDouble()
      ..strokeCap = StrokeCap.round;
    final majorPaint = Paint()
      ..color = theme.majorGraduation.withValues(alpha: 0.96)
      ..strokeWidth = math.max(0.9, radius * 0.012).toDouble()
      ..strokeCap = StrokeCap.round;

    for (var degree = 0; degree < 360; degree++) {
      final theta = degree / 360 * RotaryMath.fullTurnRadians - math.pi / 2;
      canvas.drawLine(
        _pointOnCircle(center, radius * 0.805, theta),
        _pointOnCircle(center, radius * 0.855, theta),
        minorPaint,
      );
    }
    for (var division = 0; division < divisionsPerRotation; division++) {
      final theta =
          division / divisionsPerRotation * RotaryMath.fullTurnRadians -
              math.pi / 2;
      canvas.drawLine(
        _pointOnCircle(center, radius * 0.755, theta),
        _pointOnCircle(center, radius * 0.865, theta),
        majorPaint,
      );
    }

    // Inner retaining ring and shallow finger recess.
    canvas.drawCircle(
      center,
      radius * 0.685,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.018
        ..color = theme.engraving.withValues(alpha: 0.8),
    );
    canvas.drawCircle(
      center,
      radius * 0.665,
      Paint()
        ..shader = RadialGradient(
          colors: [
            theme.recessHighlight,
            theme.recessMidtone,
            theme.recessShadow,
            theme.face,
          ],
          stops: const [0.0, 0.48, 0.88, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.665)),
    );
    canvas.drawCircle(
      center,
      radius * 0.49,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.009
        ..color = theme.bevelMidtone.withValues(alpha: 0.62),
    );
    canvas.drawCircle(
      center,
      radius * 0.048,
      Paint()
        ..shader = RadialGradient(
          colors: [
            theme.recessMidtone,
            theme.recessMidtone,
            theme.recessShadow.withValues(alpha: 0.85),
          ],
          stops: const [0.0, 0.68, 1.0],
        ).createShader(
          Rect.fromCircle(center: center, radius: radius * 0.048),
        ),      
    );
    canvas.restore();

    // A small fixed index at twelve o'clock, outside the rotating face.
    final indexPath = Path()
      ..moveTo(center.dx, center.dy - radius * 0.885)
      ..lineTo(center.dx - radius * 0.027, center.dy - radius * 0.94)
      ..lineTo(center.dx + radius * 0.027, center.dy - radius * 0.94)
      ..close();
    canvas.drawPath(
      indexPath,
      Paint()..color = theme.accent.withValues(alpha: enabled ? 0.92 : 0.35),
    );

    if (!enabled) {
      canvas.drawCircle(
        center,
        radius * 0.985,
        Paint()..color = Colors.black.withValues(alpha: 0.28),
      );
    }
  }

  Gradient _rimGradient() {
    switch (theme.surface) {
      case RotaryDialSurface.polishedChrome:
        return SweepGradient(
          colors: [
            theme.bevelShade,
            theme.bevelHighlight,
            theme.bevelMidtone,
            Colors.white,
            theme.bevelShade,
            theme.bevelHighlight,
            theme.bevelShade
          ],
          stops: const [0.0, 0.12, 0.25, 0.34, 0.52, 0.72, 1.0],
        );
      case RotaryDialSurface.satinChrome:
        return const RadialGradient(
          colors: [
            Color(0xFFF7F8F8),
            Color(0xFFBFC4C6),
            Color(0xFF777E82),
            Color(0xFF454B4F)
          ],
          stops: [0.72, 0.84, 0.94, 1.0],
        );
      case RotaryDialSurface.blackAnodized:
        return RadialGradient(colors: [
          theme.bevelHighlight,
          theme.bevelMidtone,
          theme.bevelShade,
          theme.shadow
        ], stops: const [
          0.72,
          0.84,
          0.94,
          1.0
        ]);
      case RotaryDialSurface.gunmetal:
      case RotaryDialSurface.graphite:
      case RotaryDialSurface.custom:
        return RadialGradient(colors: [
          theme.bevelHighlight,
          theme.bevelMidtone,
          theme.bevelShade,
          theme.shadow
        ], stops: const [
          0.72,
          0.84,
          0.94,
          1.0
        ]);
    }
  }

  Gradient _faceGradient() {
    switch (theme.surface) {
      case RotaryDialSurface.polishedChrome:
        return RadialGradient(
          center: const Alignment(-0.28, -0.34),
          radius: 0.95,
          colors: [theme.faceHighlight, theme.face, theme.bevelShade],
          stops: const [0.0, 0.58, 1.0],
        );
      case RotaryDialSurface.satinChrome:
      case RotaryDialSurface.blackAnodized:
      case RotaryDialSurface.gunmetal:
      case RotaryDialSurface.graphite:
      case RotaryDialSurface.custom:
        return RadialGradient(
          center: const Alignment(-0.28, -0.34),
          radius: 0.95,
          colors: [theme.faceHighlight, theme.face, theme.bevelShade],
          stops: const [0.0, 0.58, 1.0],
        );
    }
  }

  Offset _pointOnCircle(Offset center, double radius, double angle) {
    return Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );
  }

  @override
  bool shouldRepaint(covariant _RotaryFacePainter oldDelegate) {
    return angle != oldDelegate.angle ||
        divisionsPerRotation != oldDelegate.divisionsPerRotation ||
        theme != oldDelegate.theme ||
        enabled != oldDelegate.enabled;
  }
}
