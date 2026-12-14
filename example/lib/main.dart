import 'package:material_ui/material_ui.dart';
import 'package:opposed_rotary_control/opposed_rotary_control.dart';

void main() => runApp(const RotaryDemoApp());

class RotaryDemoApp extends StatelessWidget {
  const RotaryDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF171B17);
    const surface = Color(0xFF252925);
    const accent = Color(0xFFE49A5A);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Opposed Rotary Control',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          surface: surface,
          onSurface: Color(0xFFE4E3DC),
        ),
        useMaterial3: true,
      ),
      home: const RotaryDemoPage(),
    );
  }
}

class RotaryDemoPage extends StatefulWidget {
  const RotaryDemoPage({super.key});

  @override
  State<RotaryDemoPage> createState() => _RotaryDemoPageState();
}

class _RotaryDemoPageState extends State<RotaryDemoPage> {
  int _detents = 0;
  int _divisionsPerRotation = 12;
  bool _hapticsEnabled = true;
  String _finish = 'Graphite';
  bool _twoTone = false;

  OpposedRotaryTheme get _selectedTheme => switch (_finish) {
        'Satin chrome' => OpposedRotaryThemes.satinChrome,
        'Chrome' => OpposedRotaryThemes.chrome,
        'Black anodized' => OpposedRotaryThemes.blackAnodized,
        'Gunmetal' => OpposedRotaryThemes.gunmetal,
        _ => OpposedRotaryThemes.graphite,
      };

  double get _revolutions => _detents / _divisionsPerRotation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('OPPOSED ROTARY CONTROL'),
        backgroundColor: const Color(0xFF171B17),
        foregroundColor: const Color(0xFFE4E3DC),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 560;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 18 : 32,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'COUPLED ROTATION',
                        style: TextStyle(
                          color: Color(0xFFB9BDB4),
                          letterSpacing: 1.6,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 12 : 28,
                          vertical: compact ? 20 : 30,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF202520),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: const Color(0xFF454B43),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: OpposedRotaryControl(
                                value: _detents,
                                divisionsPerRotation: _divisionsPerRotation,
                                width: compact ? 340 : 520,
                                height: compact ? 170 : 250,
                                hapticsEnabled: _hapticsEnabled,
                                theme: _selectedTheme,
                                leftTheme: _twoTone
                                    ? OpposedRotaryThemes.satinChrome
                                    : null,
                                rightTheme: _twoTone
                                    ? OpposedRotaryThemes.blackAnodized
                                    : null,
                                onChanged: (value) {
                                  setState(() => _detents = value);
                                },
                                onCenterTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Center hub tapped'),
                                      duration: Duration(milliseconds: 700),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Drag either dial around its face. The paired dial follows in the opposite direction.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFB9BDB4),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _Readout(
                              label: 'DETENT POSITION',
                              value: _detents.toString(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _Readout(
                              label: 'REVOLUTIONS',
                              value: _revolutions.toStringAsFixed(2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text('DIVISIONS PER ROTATION',
                          style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 8, label: Text('8')),
                          ButtonSegment(value: 12, label: Text('12')),
                          ButtonSegment(value: 24, label: Text('24')),
                          ButtonSegment(value: 36, label: Text('36')),
                        ],
                        selected: {_divisionsPerRotation},
                        onSelectionChanged: (selection) {
                          setState(
                              () => _divisionsPerRotation = selection.first);
                        },
                      ),
                      const SizedBox(height: 20),
                      Text('DIAL FINISH', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        key: const ValueKey('dial-finish-selector'),
                        initialValue: _finish,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Graphite',
                              child: Text('Graphite (default)')),
                          DropdownMenuItem(
                              value: 'Satin chrome',
                              child: Text('Satin chrome')),
                          DropdownMenuItem(
                              value: 'Chrome', child: Text('Polished chrome')),
                          DropdownMenuItem(
                              value: 'Black anodized',
                              child: Text('Black anodized')),
                          DropdownMenuItem(
                              value: 'Gunmetal',
                              child: Text('Gunmetal / grey')),
                        ],
                        onChanged: (value) =>
                            setState(() => _finish = value ?? 'Graphite'),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Two-tone opposed dials'),
                        subtitle: const Text(
                            'Satin chrome left, black anodized right'),
                        value: _twoTone,
                        onChanged: (value) => setState(() => _twoTone = value),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Haptic detents'),
                        subtitle: const Text(
                            'One selection haptic for each division crossed'),
                        value: _hapticsEnabled,
                        onChanged: (value) =>
                            setState(() => _hapticsEnabled = value),
                        activeTrackColor: const Color(0xFFE49A5A),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _detents = 0),
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('RESET BOTH DIALS'),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'INTERACTION NOTES',
                        style: TextStyle(
                          color: Color(0xFFB9BDB4),
                          letterSpacing: 1.4,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const _Note(
                          text:
                              'Left dial clockwise advances the shared detent count.'),
                      const _Note(
                          text:
                              'Right dial counterclockwise advances the same count.'),
                      const _Note(
                          text:
                              'Each crossed division emits one haptic event when enabled.'),
                      const _Note(
                          text:
                              'The 360 face graduations are visual; divisions per rotation define the detents.'),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF252925),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9FA69B),
              fontSize: 10,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFE8E5DC),
              fontSize: 26,
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7, right: 10),
            child: Icon(Icons.circle, size: 5, color: Color(0xFFE49A5A)),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFFB9BDB4), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
