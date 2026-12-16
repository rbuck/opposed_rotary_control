# Opposed Rotary Control

A reusable Flutter widget package for mechanically coupled rotary controls.

`opposed_rotary_control` provides two rotary dials that operate in opposition: rotating one dial clockwise rotates the other counterclockwise. The package handles rotation mechanics, cumulative detent tracking, rendering, and optional haptic feedback, while leaving the meaning of the controls to the application.

![alt text](image.png)

## Features

- **Opposed rotation** — two mechanically coupled rotary controls with opposite directions of rotation.
- **Signed cumulative detents** — tracks positive and negative rotation across multiple revolutions without losing accumulated position.
- **Optional travel bounds** — inclusive, independently optional integer limits; both wheels stop together and reverse immediately.
- **Configurable divisions** — configure the number of operational detents per revolution.
- **Rotary graduations** — 360 visual graduation marks around each dial, independent of the operational detent count.
- **Metallic finishes** — five built-in dial finishes:
  - Graphite
  - Satin chrome
  - Polished chrome
  - Black anodized
  - Gunmetal / grey
- **Haptic feedback** — optional feedback when operational detents are crossed, including multiple detents crossed during one gesture.
- **Center interaction** — independent center-tap interaction.
- **Circular touch interaction** — rotation gestures are restricted to the dial face.
- **Configurable appearance** — supports application-controlled sizing and presentation.

## Repository structure

```text
opposed_rotary_control/
├── lib/
│   ├── opposed_rotary_control.dart
│   └── src/
├── test/
├── example/
│   ├── lib/
│   │   └── main.dart
│   └── test/
│       └── widget_test.dart
├── pubspec.yaml
├── analysis_options.yaml
├── CHANGELOG.md
├── LICENSE
└── README.md
```

The `lib/` directory contains the public package API and implementation.

The `test/` directory contains the package's unit and widget tests.

The `example/` directory contains a demonstration application and its widget tests. Platform-specific runner projects are generated locally when needed rather than maintained in the package repository.

## Installation

Add the package to your application's `pubspec.yaml`:

```yaml
dependencies:
  opposed_rotary_control:
    git:
      url: https://github.com/OWNER/opposed_rotary_control.git
      ref: v0.4.0
```

Replace `OWNER` and `v0.4.0` with the actual repository owner and published release tag.

Then run:

```bash
flutter pub get
```

Pinning a release tag rather than depending on the `main` branch provides reproducible dependency resolution.

## Example application

The repository includes an example application demonstrating the rotary controls and their configuration.

The example demonstrates:

- Coupled clockwise and counterclockwise rotation.
- Detent position and revolution tracking.
- Configurable divisions per rotation.
- Selection of all five built-in dial finishes.
- Haptic detent feedback.
- Resetting both dials.

To run the example, first generate the platform runner for your development platform if necessary.

For macOS:

```bash
cd example
flutter create --platforms=macos .
flutter pub get
flutter run -d macos
```

The example's Dart source and configuration are maintained in the repository; generated platform projects do not need to be committed.

## Rotation and detent model

The control maintains a signed cumulative detent position.

Positive and negative rotation are preserved across complete revolutions. The visual angle wraps around the dial, but the accumulated detent position does not.

For example, with 12 divisions per revolution:

| Rotation | Cumulative detents |
|---|---:|
| One revolution clockwise | +12 |
| One revolution counterclockwise | -12 |
| Two revolutions clockwise | +24 |
| Two revolutions counterclockwise | -24 |

The two dials operate in opposition. Their rotation directions are coupled, while the application can use the resulting detent position for its own purposes.

### Travel bounds

Pass optional `minValue` and `maxValue` as absolute, inclusive cumulative
detent positions. Omit either bound for unrestricted travel in that direction.

```dart
OpposedRotaryControl(
  value: position,
  minValue: -18,
  maxValue: 30,
  onChanged: onPositionChanged,
)
```

The parent provides a value within the current bounds and may update either
bound at runtime. Both wheels share one integer encoder. Movement at a hard
stop is discarded without callbacks or haptics, including during a continuing
gesture. Reversing releases the stop immediately.

## Package responsibilities

The package is responsible for the rotary control's mechanics and presentation:

- Rotation and direction coupling.
- Detent calculation and crossing detection.
- Visual rendering and built-in finishes.
- Haptic feedback at detent crossings.
- Touch interaction and center-tap handling.

The consuming application is responsible for the meaning of the control:

- Interpreting detent positions.
- Application-specific values and behavior.
- Accessibility and application-wide settings.
- User preferences, including whether haptic feedback is enabled.

This separation allows the widget to be reused for different applications without introducing domain-specific behavior into the package.

## Development and testing

Run the package tests from the repository root:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

Run the example tests:

```bash
cd example
flutter test
flutter analyze
```

## Dependencies

The package declares its dependencies in `pubspec.yaml`.

To inspect dependency updates:

```bash
flutter pub outdated
```

To update dependencies within the existing version constraints:

```bash
flutter pub upgrade
```

Review dependency and lockfile changes before committing them.

## Contributing

Bug reports, suggestions, and improvements are welcome.

Please include:

- Flutter and Dart SDK versions.
- A description of the observed behavior.
- Steps to reproduce the issue.
- Expected and actual results.
- A minimal reproduction where possible.

## License

See [LICENSE](LICENSE) for the terms governing use and distribution of this project.
