import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive_in_action/demo_screen.dart';
import 'package:rive_in_action/main.dart';

void main() {
  // Made on a Mac: other platforms draw text and shadows a little
  // differently, so CI (Linux) leaves this test out with --exclude-tags.
  testWidgets('demo screen', tags: ['golden'], (tester) async {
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
