import 'package:flutter/widgets.dart';
import 'package:rive/rive.dart';
import 'package:rive_in_action/potion/potion_state.dart';
import 'package:rive_in_action/potion/potion_still.dart';

/// The animated potion (`assets/animations/potion.riv`, 240 x 240).
///
/// Flutter decides, Rive draws: the widget takes plain values and maps each
/// change to the file's view model. The file reports back through
/// [onRevealDone], so no animation length is copied into Dart.
class PotionRive extends StatefulWidget {
  const new({
    required this.state,
    super.key,
    this.color = PotionColor.purple,
    this.level = 0.6,
    this.splashes = 0,
    this.size = 240,
    this.onRevealDone,
  });

  final PotionState state;
  final PotionColor color;

  /// How full the bottle is, 0–1. The file eases the liquid there.
  final double level;

  /// Each increase plays one splash. A trigger is an event; a counter turns
  /// it into state that a widget can compare with its previous value.
  final int splashes;

  final double size;

  /// The [PotionState.done] animation reached its reveal.
  final VoidCallback? onRevealDone;

  /// Draws only the still. Tests set it: the animation loops forever, so
  /// `pumpAndSettle` would time out.
  static bool debugStill = false;

  @override
  State<PotionRive> createState() => _PotionRiveState();
}

class _PotionRiveState extends State<PotionRive> {
  // Loaded once and kept for the widget's life: rebuilds reuse the file.
  late final _fileLoader = FileLoader.fromAsset(
    'assets/animations/potion.riv',
    riveFactory: Factory.rive,
  );

  ViewModelInstanceEnum? _state;
  ViewModelInstanceNumber? _color;
  ViewModelInstanceNumber? _level;
  ViewModelInstanceTrigger? _splash;
  ViewModelInstanceTrigger? _revealDone;

  bool get _animated =>
      !PotionRive.debugStill && !MediaQuery.disableAnimationsOf(context);

  void _onLoaded(RiveLoaded loaded) {
    final viewModel = loaded.viewModelInstance;
    if (viewModel == null) return;
    // Set before the first frame, so the file opens straight on them.
    _state = viewModel.enumerator('state')?..value = widget.state.name;
    _color = viewModel.number('color')
      ?..value = widget.color.riveValue.toDouble();
    _level = viewModel.number('level')?..value = widget.level;
    _splash = viewModel.trigger('splash');
    _revealDone = viewModel.trigger('revealDone')?..addListener(_onRevealDone);
    // Changes after the first frame blend. Before it, the Any State
    // transitions would beat Entry and fade in from the file's setup pose.
    final ready = viewModel.boolean('ready');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ready?.value = true;
    });
  }

  void _onRevealDone(bool _) => widget.onRevealDone?.call();

  @override
  void didUpdateWidget(PotionRive old) {
    super.didUpdateWidget(old);
    if (widget.state != old.state) _state?.value = widget.state.name;
    if (widget.color != old.color) {
      _color?.value = widget.color.riveValue.toDouble();
    }
    if (widget.level != old.level) _level?.value = widget.level;
    if (widget.splashes > old.splashes) _splash?.trigger();
  }

  @override
  void dispose() {
    _revealDone?.removeListener(_onRevealDone);
    _fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = PotionStill(
      size: widget.size,
      color: widget.color,
      level: widget.level,
    );
    if (!_animated) return still;
    return SizedBox.square(
      dimension: widget.size,
      child: RiveWidgetBuilder(
        fileLoader: _fileLoader,
        artboardSelector: const ArtboardNamed('Potion'),
        stateMachineSelector: const StateMachineNamed('Potion'),
        dataBind: DataBind.auto(),
        onLoaded: _onLoaded,
        builder: (context, state) => switch (state) {
          RiveLoaded(:final controller) => RiveWidget(controller: controller),
          // Loading or failed: the same drawing, standing still.
          RiveLoading() || RiveFailed() => still,
        },
      ),
    );
  }
}
