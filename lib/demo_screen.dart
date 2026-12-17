import 'package:material_ui/material_ui.dart';
import 'package:rive_in_action/potion/potion_rive.dart';
import 'package:rive_in_action/potion/potion_state.dart';
import 'package:rive_in_action/reveal_log.dart';

/// The demo: the potion, and the controls that drive it.
class DemoScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  PotionState _state = PotionState.idle;
  PotionColor _color = PotionColor.purple;
  var _level = 0.6;
  var _splashes = 0;
  var _reduceMotion = false;
  final _reveals = <DateTime>[];

  static const Map<PotionColor, Color> _swatches = {
    PotionColor.purple: Color(0xFF9B6BFF),
    PotionColor.teal: Color(0xFF3FD6C6),
    PotionColor.amber: Color(0xFFFFB347),
    PotionColor.rose: Color(0xFFFF6B9A),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('Rive in action', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Center(
                  // Reduced motion for this subtree only, as the
                  // system setting would do for the whole app.
                  child: MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: _reduceMotion),
                    child: PotionRive(
                      state: _state,
                      color: _color,
                      level: _level,
                      splashes: _splashes,
                      onRevealDone: () =>
                          setState(() => _reveals.insert(0, DateTime.now())),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedButton<PotionState>(
                  segments: [
                    for (final state in PotionState.values)
                      ButtonSegment(value: state, label: Text(state.name)),
                  ],
                  selected: {_state},
                  onSelectionChanged: (selected) =>
                      setState(() => _state = selected.single),
                ),
                const SizedBox(height: 16),
                Text('level ${_level.toStringAsFixed(2)}'),
                Slider(
                  value: _level,
                  onChanged: (value) => setState(() => _level = value),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in _swatches.entries)
                      ChoiceChip(
                        avatar: CircleAvatar(backgroundColor: entry.value),
                        label: Text(entry.key.name),
                        selected: _color == entry.key,
                        onSelected: (_) => setState(() => _color = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => setState(() => _splashes++),
                  icon: const Icon(Icons.water_drop),
                  label: const Text('Splash'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reduce motion'),
                  value: _reduceMotion,
                  onChanged: (value) => setState(() => _reduceMotion = value),
                ),
                RevealLog(reveals: _reveals),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
