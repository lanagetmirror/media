import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:media_core/media_core.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'home_page.dart';
import 'platform.dart';
import 'player_page.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PlaybackEngine.ensureInitialized();

  final store = SettingsStore(
    File('${await AndroidPlatform.filesDir()}/settings.json'),
  );
  final app = AppState(store: store, settings: await store.load());

  runApp(MobileApp(app: app));

  // Opened from a file manager with "Open with"?
  final initial = await AndroidPlatform.initialUri();
  if (initial != null) app.play(initial);
  AndroidPlatform.onOpenUri(app.play);
}

/// The one engine and video surface the whole app shares.
class AppState {
  AppState({required this.store, required PlayerSettings settings})
      : engine = PlaybackEngine(settings: settings) {
    video = VideoController(
      engine.player,
      configuration: VideoControllerConfiguration(
        hwdec: PlaybackEngine.hwdecFor(settings),
      ),
    );
  }

  final SettingsStore store;
  final PlaybackEngine engine;
  late final VideoController video;

  Future<void> pickAndPlay() async {
    final uri = await AndroidPlatform.pickFile();
    if (uri != null) await play(uri);
  }

  Future<void> play(String uri) async {
    final name = await AndroidPlatform.displayName(uri) ?? 'Video';
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    // Replace a player that is already open instead of stacking a second.
    nav.popUntil((r) => r.isFirst);
    nav.push(MaterialPageRoute<void>(
      builder: (_) => PlayerPage(app: this, uri: uri, title: name),
    ));
  }

  Future<void> saveSettings(PlayerSettings s) async {
    await engine.applySettings(s);
    try {
      await store.save(s);
    } on Object {
      // Settings are a convenience; never let a write failure stop playback.
    }
  }
}

class MobileApp extends StatelessWidget {
  const MobileApp({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Player',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: HomePage(app: app),
    );
  }
}
