import 'package:material_ui/material_ui.dart';
import 'package:media_core/media_core.dart';

import 'player_controller.dart';
import 'player_screen.dart';

/// Windows starts the app with the file path as the first argument when the
/// user picks "Open with" in Explorer (or drops a file on the .exe).
Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  PlaybackEngine.ensureInitialized();

  final store = SettingsStore.defaultLocation();
  final settings = await store.load();
  final controller = PlayerController(store: store, settings: settings);

  final initialFile = args.where((a) => !a.startsWith('--')).firstOrNull;
  if (initialFile != null) controller.open(initialFile);

  runApp(DesktopApp(controller: controller));
}

class DesktopApp extends StatelessWidget {
  const DesktopApp({super.key, required this.controller});

  final PlayerController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: PlayerScreen(controller: controller),
    );
  }
}
