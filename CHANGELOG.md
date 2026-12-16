## 0.4.0

- Added optional inclusive integer travel bounds to the shared rotary encoder.
- Adopted fixed-point gesture tracking with authoritative cumulative integer
  detents, no overshoot accumulation, and immediate reversal at hard stops.
- Preserved per-detent callbacks, opposed rotation, and existing rendering.

## 0.2.0

- Added injectable `RotaryHaptics` feedback with a platform selection-click default.
- Kept haptic generation inside the package and tied it to committed detent crossings.
- Added tests for injected feedback and disabling feedback.
- Preserved signed, cumulative detent positions across positive and negative revolutions; only rendered angles wrap.

## 0.1.0

- Initial standalone opposed rotary control package.

## 0.3.0

- Added built-in graphite, satin chrome, polished chrome, black anodized, and gunmetal dial themes.
- Added configurable material surface types and separate major/minor graduation colors.
- Added `OpposedRotaryTheme.copyWith` for application-defined palettes.
- Added independent optional `leftTheme` and `rightTheme` overrides; both default to `theme`.
- Updated the example with finish selection and a two-tone demonstration.
