import 'dart:async';

import 'package:rive_in_action/potion/potion_rive.dart';

/// Runs before every test file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // The potion loops forever, so `pumpAndSettle` would never settle.
  // Widget tests see its still; potion_file_test.dart runs the real file.
  PotionRive.debugStill = true;
  await testMain();
}
