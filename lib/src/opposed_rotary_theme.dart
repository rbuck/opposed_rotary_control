import 'package:material_ui/material_ui.dart';

/// Physical finish used to render the stationary rim and rotating dial face.
enum RotaryDialSurface {
  /// Fine directional brushed-metal appearance.
  satinChrome,

  /// Bright, highly reflective metallic appearance.
  polishedChrome,

  /// Dark anodized-metal appearance.
  blackAnodized,

  /// Neutral gunmetal appearance.
  gunmetal,

  /// Original subtly green graphite instrument finish.
  graphite,

  /// Uses the supplied palette with the standard custom gradients.
  custom,
}

/// Immutable material and marking palette for a rotary dial.
///
/// Colors are deliberately separate from [surface]: the surface controls the
/// material treatment, while the palette controls the rim, face, graduations,
/// indicator, and recessed center. This lets applications create their own
/// instrument styles without replacing the painter or rotary mechanics.
@immutable
class OpposedRotaryTheme {
  const OpposedRotaryTheme({
    this.surface = RotaryDialSurface.graphite,
    this.shadow = const Color(0xFF101210),
    this.bevelHighlight = const Color(0xFF777B72),
    this.bevelMidtone = const Color(0xFF50554D),
    this.bevelShade = const Color(0xFF252925),
    this.faceHighlight = const Color(0xFF41453F),
    this.face = const Color(0xFF292D28),
    this.engraving = const Color(0xFF171B17),
    this.minorGraduation = const Color(0xFF555C50),
    this.majorGraduation = const Color(0xFFD9DCD4),
    this.recessShadow = const Color(0xFF111410),
    this.recessMidtone = const Color(0xFF222720),
    this.recessHighlight = const Color(0xFF555C50),
    this.accent = const Color(0xFFE49A5A),
  });

  final RotaryDialSurface surface;
  final Color shadow;
  final Color bevelHighlight;
  final Color bevelMidtone;
  final Color bevelShade;
  final Color faceHighlight;
  final Color face;
  final Color engraving;
  final Color minorGraduation;
  final Color majorGraduation;
  final Color recessShadow;
  final Color recessMidtone;
  final Color recessHighlight;
  final Color accent;

  /// Creates a copy with selected palette or material properties changed.
  OpposedRotaryTheme copyWith({
    RotaryDialSurface? surface,
    Color? shadow,
    Color? bevelHighlight,
    Color? bevelMidtone,
    Color? bevelShade,
    Color? faceHighlight,
    Color? face,
    Color? engraving,
    Color? minorGraduation,
    Color? majorGraduation,
    Color? recessShadow,
    Color? recessMidtone,
    Color? recessHighlight,
    Color? accent,
  }) =>
      OpposedRotaryTheme(
        surface: surface ?? this.surface,
        shadow: shadow ?? this.shadow,
        bevelHighlight: bevelHighlight ?? this.bevelHighlight,
        bevelMidtone: bevelMidtone ?? this.bevelMidtone,
        bevelShade: bevelShade ?? this.bevelShade,
        faceHighlight: faceHighlight ?? this.faceHighlight,
        face: face ?? this.face,
        engraving: engraving ?? this.engraving,
        minorGraduation: minorGraduation ?? this.minorGraduation,
        majorGraduation: majorGraduation ?? this.majorGraduation,
        recessShadow: recessShadow ?? this.recessShadow,
        recessMidtone: recessMidtone ?? this.recessMidtone,
        recessHighlight: recessHighlight ?? this.recessHighlight,
        accent: accent ?? this.accent,
      );
}

/// Ready-made instrument finishes. All presets can be customized with
/// [OpposedRotaryTheme.copyWith].
abstract final class OpposedRotaryThemes {
  /// Original graphite appearance; retained as the default for compatibility.
  static const graphite = OpposedRotaryTheme();

  /// Brushed silver rim and subdued charcoal face with bright markings.
  static const satinChrome = OpposedRotaryTheme(
    surface: RotaryDialSurface.satinChrome,
    shadow: Color(0xFF343638),
    bevelHighlight: Color(0xFFF0F1F0),
    bevelMidtone: Color(0xFFB8BCBE),
    bevelShade: Color(0xFF62676A),
    faceHighlight: Color(0xFF45494B),
    face: Color(0xFF25292B),
    engraving: Color(0xFF33383A),
    minorGraduation: Color(0xFFBFC4C6),
    majorGraduation: Color(0xFFF5F5F2),
    recessShadow: Color(0xFF17191A),
    recessMidtone: Color(0xFF555B5E),
    recessHighlight: Color(0xFFD4D7D8),
    accent: Color(0xFFE5A66E),
  );

  /// Highly reflective chrome rim with a deep black face.
  static const chrome = OpposedRotaryTheme(
    surface: RotaryDialSurface.polishedChrome,
    shadow: Color(0xFF090A0B),
    bevelHighlight: Color(0xFFFFFFFF),
    bevelMidtone: Color(0xFFBFC4C8),
    bevelShade: Color(0xFF343A40),
    faceHighlight: Color(0xFF34383C),
    face: Color(0xFF171A1D),
    engraving: Color(0xFF08090A),
    minorGraduation: Color(0xFFBFC5C9),
    majorGraduation: Color(0xFFFFFFFF),
    recessShadow: Color(0xFF08090A),
    recessMidtone: Color(0xFF555B60),
    recessHighlight: Color(0xFFE7EAEC),
    accent: Color(0xFFE7E9EB),
  );

  /// Black anodized rim and face with warm-white graduations.
  static const blackAnodized = OpposedRotaryTheme(
    surface: RotaryDialSurface.blackAnodized,
    shadow: Color(0xFF050505),
    bevelHighlight: Color(0xFF777777),
    bevelMidtone: Color(0xFF303030),
    bevelShade: Color(0xFF111111),
    faceHighlight: Color(0xFF292929),
    face: Color(0xFF101010),
    engraving: Color(0xFF050505),
    minorGraduation: Color(0xFFB9B9B5),
    majorGraduation: Color(0xFFF3F0E8),
    recessShadow: Color(0xFF050505),
    recessMidtone: Color(0xFF292929),
    recessHighlight: Color(0xFF777777),
    accent: Color(0xFFE0B27B),
  );

  /// Neutral gunmetal finish with soft, light-grey markings.
  static const gunmetal = OpposedRotaryTheme(
    surface: RotaryDialSurface.gunmetal,
    shadow: Color(0xFF111315),
    bevelHighlight: Color(0xFFB3B7B9),
    bevelMidtone: Color(0xFF686E72),
    bevelShade: Color(0xFF34393D),
    faceHighlight: Color(0xFF555B60),
    face: Color(0xFF383E42),
    engraving: Color(0xFF202427),
    minorGraduation: Color(0xFFB4B9BB),
    majorGraduation: Color(0xFFE5E7E6),
    recessShadow: Color(0xFF202427),
    recessMidtone: Color(0xFF555C61),
    recessHighlight: Color(0xFFB8BEC1),
    accent: Color(0xFFD6A16F),
  );
}
