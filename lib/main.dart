import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';
import 'package:rive_in_action/demo_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Rive's native runtime, once, before any file loads.
  await RiveNative.init();
  runApp(const RiveInActionApp());
}

class RiveInActionApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rive in action',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B6BFF),
          brightness: Brightness.dark,
          surface: const Color(0xFF0E0B24),
        ),
      ),
      home: const DemoScreen(),
    );
  }
}
