import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';
import 'package:rive_in_action/demo_screen.dart';
import 'package:rive_in_action/potion/potion_rive.dart';
import 'package:rive_in_action/potion/potion_state.dart';
import 'package:rive_in_action/potion/potion_still.dart';

void main() {
  testWidgets('tests see the still', (tester) async {
    await tester.pumpWidget(const PotionRive(state: PotionState.idle));
    expect(find.byType(PotionStill), findsOneWidget);
    expect(find.byType(RiveWidgetBuilder), findsNothing);
  });

  testWidgets('reduced motion shows the still, even when animating', (
    tester,
  ) async {
    PotionRive.debugStill = false;
    addTearDown(() => PotionRive.debugStill = true);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: PotionRive(state: PotionState.brewing),
      ),
    );
    expect(find.byType(PotionStill), findsOneWidget);
    expect(find.byType(RiveWidgetBuilder), findsNothing);
  });

  testWidgets('the still shows the chosen colour and level', (tester) async {
    await tester.pumpWidget(
      const PotionRive(
        state: PotionState.idle,
        color: PotionColor.teal,
        level: 0.3,
      ),
    );
    final still = tester.widget<PotionStill>(find.byType(PotionStill));
    expect(still.color, PotionColor.teal);
    expect(still.level, 0.3);
  });

  testWidgets('each colour maps to its own number', (tester) async {
    final values = PotionColor.values.map((c) => c.riveValue).toSet();
    expect(values, {0, 1, 2, 3});
  });

  testWidgets('the demo passes its controls to the potion', (tester) async {
    tester.view.physicalSize = const Size(440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: DemoScreen()));
    PotionRive potion() => tester.widget(find.byType(PotionRive));

    await tester.tap(find.text('brewing'));
    await tester.pump();
    expect(potion().state, PotionState.brewing);

    await tester.tap(find.text('teal'));
    await tester.pump();
    expect(potion().color, PotionColor.teal);

    await tester.tap(find.text('Splash'));
    await tester.pump();
    expect(potion().splashes, 1);
  });
}
