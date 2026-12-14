import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opposed_rotary_control_example/main.dart';

void main() {
  testWidgets('rotary demo displays its controls and finish selector', (
    tester,
  ) async {
    await tester.pumpWidget(const RotaryDemoApp());

    expect(find.text('OPPOSED ROTARY CONTROL'), findsOneWidget);
    expect(find.text('COUPLED ROTATION'), findsOneWidget);
    expect(find.text('DETENT POSITION'), findsOneWidget);
    expect(find.text('REVOLUTIONS'), findsOneWidget);
    expect(find.text('DIVISIONS PER ROTATION'), findsOneWidget);
    expect(find.text('DIAL FINISH'), findsOneWidget);
    expect(find.text('Two-tone opposed dials'), findsOneWidget);
    expect(find.text('Haptic detents'), findsOneWidget);
    expect(find.text('RESET BOTH DIALS'), findsOneWidget);

    // Bring the finish selector into the visible test viewport.
    final finishSelector = find.byKey(const Key('dial-finish-selector'));
    await tester.ensureVisible(finishSelector);
    await tester.pumpAndSettle();

    // Verify that all built-in material finishes are available.
    await tester.tap(finishSelector);
    await tester.pumpAndSettle();

    expect(find.text('Graphite (default)'), findsNWidgets(2));
    expect(find.text('Satin chrome'), findsOneWidget);
    expect(find.text('Polished chrome'), findsOneWidget);
    expect(find.text('Black anodized'), findsOneWidget);
    expect(find.text('Gunmetal / grey'), findsOneWidget);
  });
}
