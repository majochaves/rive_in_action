import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive_in_action/demo_screen.dart';
import 'package:rive_in_action/main.dart';

void main() {
  testWidgets('demo screen', (tester) async {
    tester.view
      ..physicalSize = const Size(440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RiveInActionApp());
    // The still is an SVG: let it load.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(DemoScreen),
      matchesGoldenFile('goldens/demo_screen.png'),
    );
  });
}
