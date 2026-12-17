import 'package:material_ui/material_ui.dart';

/// The `revealDone` events the potion has reported, newest first.
class RevealLog extends StatelessWidget {
  const new({required this.reveals, super.key});

  final List<DateTime> reveals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String time(DateTime t) =>
        [t.hour, t.minute, t.second].map((n) => '$n'.padLeft(2, '0')).join(':');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('revealDone', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        if (reveals.isEmpty)
          Text('Nothing yet: pick "done".', style: theme.textTheme.bodySmall)
        else
          for (final reveal in reveals.take(5))
            Text(time(reveal), style: theme.textTheme.bodySmall),
      ],
    );
  }
}
