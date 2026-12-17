import 'dart:io' as io;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:rive/rive.dart';
import 'package:rive_in_action/potion/potion_state.dart';

/// What `PotionRive` relies on, checked against the real file in Rive's
/// runtime. Needs Rive's native library once per machine:
/// `dart run rive_native:setup --platform macos` (or `linux`).
void main() {
  late File file;

  setUpAll(() async {
    await RiveNative.init();
    final bytes = io.File('assets/animations/potion.riv').readAsBytesSync();
    file = (await File.decode(bytes, riveFactory: Factory.flutter))!;
  });

  tearDownAll(() => file.dispose());

  /// The artboard, its state machine and a bound view model, set up the way
  /// the widget does it.
  ({Artboard artboard, StateMachine machine, ViewModelInstance viewModel})
  open({PotionState state = PotionState.idle}) {
    final artboard = file.artboard('Potion')!;
    final machine = artboard.stateMachine('Potion')!;
    final viewModel = file
        .defaultArtboardViewModel(artboard)!
        .createDefaultInstance()!;
    machine.bindViewModelInstance(viewModel);
    viewModel.enumerator('state')!.value = state.name;
    return (artboard: artboard, machine: machine, viewModel: viewModel);
  }

  void close(
    ({Artboard artboard, StateMachine machine, ViewModelInstance viewModel}) r,
  ) {
    r.viewModel.dispose();
    r.machine.dispose();
    r.artboard.dispose();
  }

  void advance(StateMachine machine, Duration time) {
    const frame = 1 / 60;
    for (var t = 0.0; t < time.inMicroseconds / 1e6; t += frame) {
      machine.advanceAndApply(frame);
    }
  }

  test('the file has every property the widget uses', () {
    final r = open();
    final viewModel = r.viewModel;
    expect(r.artboard.widthOriginal, 240);
    expect(r.artboard.heightOriginal, 240);
    expect(viewModel.enumerator('state'), isNotNull);
    expect(viewModel.number('color'), isNotNull);
    expect(viewModel.number('level'), isNotNull);
    expect(viewModel.boolean('ready'), isNotNull);
    expect(viewModel.trigger('splash'), isNotNull);
    expect(viewModel.trigger('revealDone'), isNotNull);
    // `ready` must start false: the widget sets it after the first frame.
    expect(viewModel.boolean('ready')!.value, isFalse);
    close(r);
  });

  test('every PotionState is a value of the file enum', () {
    final r = open();
    for (final state in PotionState.values) {
      r.viewModel.enumerator('state')!.value = state.name;
      expect(r.viewModel.enumerator('state')!.value, state.name);
    }
    close(r);
  });

  test('done reports the reveal once, by itself', () {
    final r = open(state: PotionState.done);
    var reveals = 0;
    r.viewModel.trigger('revealDone')!.addListener((_) => reveals++);
    advance(r.machine, const Duration(seconds: 3));
    expect(reveals, 1);
    close(r);
  });

  test('a splash changes what is drawn', () async {
    final r = open();
    advance(r.machine, const Duration(milliseconds: 200));
    final before = await pixels(r.artboard);
    r.viewModel.trigger('splash')!.trigger();
    advance(r.machine, const Duration(milliseconds: 200));
    final after = await pixels(r.artboard);
    expect(after, isNot(equals(before)));
    close(r);
  });
}

/// The artboard drawn into an image, as raw RGBA bytes.
Future<List<int>> pixels(Artboard artboard) async {
  final recorder = ui.PictureRecorder();
  final renderer = Renderer.make(ui.Canvas(recorder));
  artboard.draw(renderer);
  // Flushes the drawing into the canvas.
  renderer.dispose();
  final image = await recorder.endRecording().toImage(240, 240);
  final bytes = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  return bytes;
}
