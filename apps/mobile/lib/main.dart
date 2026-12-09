import 'package:material_ui/material_ui.dart';
import 'package:media_core/media_core.dart';

/// Android app shell. Playback arrives in the Android milestone; for now it
/// only proves the app builds against the shared core package.
void main() => runApp(const MobileApp());

class MobileApp extends StatelessWidget {
  const MobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Player',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark),
      home: Scaffold(
        body: Center(
          child: Text(
            'Android player coming soon.\n'
            'Recognises ${playableExtensions.length} file types.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
