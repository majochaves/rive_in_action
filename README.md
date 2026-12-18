# Rive in action

The companion repo for the talk **"Rive en acción: cómo integrar animaciones interactivas en Flutter"** (Flutter Málaga, December 2026) by María José Chaves.

A small Flutter app with one animated potion bottle, wired the way the talk describes: Flutter decides what happens, Rive draws it.

## Run it

```bash
flutter pub get
flutter run -d macos   # or an iOS / Android device
```

Built with Flutter 3.50 (Dart 3.14) and `rive` 0.14.

## What's inside

| | |
|---|---|
| `assets/animations/potion.riv` | The Rive file: artboard `Potion` (240 × 240), state machine `Potion`, view model `Potion` |
| `lib/potion/potion_rive.dart` | The widget: plain parameters in, view model values out |
| `lib/potion/potion_still.dart` | The same drawing, standing still, in the chosen colour and level: shown while loading, if loading fails, in tests and with reduced motion |
| `lib/potion/potion_state.dart` | The Dart enums that match the file's values |
| `lib/demo_screen.dart` | Controls for every property, and a log of what the file reports back |

### The view model

| Property | Type | What it does |
|---|---|---|
| `state` | enum `idle` · `brewing` · `done` | The main layer: idle sways, brewing bubbles, done hops once |
| `color` | number 0–3 | The colour layer: purple, teal, amber, rose |
| `level` | number 0–1 | How full the bottle is; the file eases the liquid there |
| `splash` | trigger | Flutter → Rive: plays one splash |
| `revealDone` | trigger | Rive → Flutter: fired by an event at the end of `done` |
| `ready` | boolean | Flutter sets it after the first frame, so the first colour is set instantly and only later changes blend |

## Patterns worth copying

- **Load the file once.** `late final _fileLoader = FileLoader.fromAsset(...)` in the State, disposed with it. Rebuilds reuse it.
- **Parameters in, view model out.** The widget takes plain Dart values; `didUpdateWidget` writes only what changed to the view model.
- **Events as counters.** A trigger is something that *happens*, and a widget describes what something *is*. The widget takes `splashes`, an int; each increase fires the trigger once.
- **The file reports back.** `done` ends in a Rive event; a listener turns it into the `revealDone` trigger, and the widget calls `onRevealDone`. No animation length is copied into Dart.
- **A still for everything that isn't the animation.** Loading, failure, tests and reduced motion all draw `PotionStill`. Tests set `PotionRive.debugStill` (my own flag, not part of Rive), since a looping animation never lets `pumpAndSettle` finish.

## Tests

```bash
dart run rive_native:setup --platform macos   # once: Rive's native library for tests
flutter test
```

- `potion_file_test.dart` runs the real `.riv` file without a widget: it checks every property the widget uses exists, that every `PotionState` is a value of the file's enum, that `done` fires `revealDone` exactly once, and that a splash changes the pixels.
- `potion_rive_test.dart` checks tests see the still.
- `demo_screen_golden_test.dart` is a golden of the demo screen. It was made on macOS, so CI (Linux) skips it with `--exclude-tags golden`.

## Learning Rive

- [Rive's YouTube channel](https://www.youtube.com/@Rive_app): clear tutorials with exercises, from the editor basics to data binding.
- [Rive docs](https://rive.app/docs), including [the Flutter runtime](https://rive.app/docs/runtimes/flutter/flutter).
- Everything in this repo can be made on Rive's free plan.

## License

The code is MIT (see `LICENSE`). The potion artwork in `assets/animations/potion.riv` and `lib/potion/potion_still.dart` was made for this talk by María José Chaves and is shared under the same license.
