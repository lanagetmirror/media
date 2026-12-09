import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:media_core/media_core.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// Everything the desktop UI needs: the shared engine, the video surface,
/// saved settings, and small bits of screen state.
class PlayerController extends ChangeNotifier {
  PlayerController({required this.store, required PlayerSettings settings})
      : engine = PlaybackEngine(settings: settings) {
    video = VideoController(
      engine.player,
      configuration: VideoControllerConfiguration(
        hwdec: PlaybackEngine.hwdecFor(settings),
      ),
    );
    _subs.add(engine.player.stream.error.listen((message) {
      error = message;
      notifyListeners();
    }));
  }

  final SettingsStore store;
  final PlaybackEngine engine;
  late final VideoController video;
  final List<StreamSubscription<Object?>> _subs = [];

  String? currentPath;
  String? error;
  bool showInfo = false;
  bool fullscreen = false;

  PlayerSettings get settings => engine.settings;

  String get title => currentPath == null
      ? 'Media Player'
      : currentPath!.split(RegExp(r'[\\/]')).last;

  Future<void> open(String path) async {
    if (isSubtitlePath(path) && currentPath != null) {
      // Dropping a subtitle file on a playing video adds it as a track.
      await engine.native.command(['sub-add', path, 'select']);
      return;
    }
    currentPath = path;
    error = null;
    notifyListeners();
    await engine.open(path);
    await _save(settings.copyWith(lastFolder: File(path).parent.path));
  }

  Future<void> pickAndOpen() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Video and audio', extensions: playableExtensions),
        XTypeGroup(label: 'Subtitles', extensions: subtitleExtensions),
        XTypeGroup(label: 'All files'),
      ],
      initialDirectory: settings.lastFolder,
    );
    if (file != null) await open(file.path);
  }

  Future<void> setVolume(double volume) async {
    await engine.setVolume(volume);
    notifyListeners();
    await _save(engine.settings);
  }

  Future<void> changeVolume(double delta) =>
      setVolume(engine.player.state.volume + delta);

  Future<void> toggleMute() async {
    await engine.toggleMute();
    notifyListeners();
  }

  Future<void> setSoftwareDecoding(bool software) async {
    final s = settings.copyWith(
      hardwareDecoding:
          software ? HardwareDecoding.off : HardwareDecoding.auto,
    );
    await engine.applySettings(s);
    notifyListeners();
    await _save(s);
  }

  Future<void> frameStep({bool back = false}) =>
      engine.native.command([back ? 'frame-back-step' : 'frame-step']);

  void toggleInfo() {
    showInfo = !showInfo;
    notifyListeners();
  }

  Future<void> setFullscreen(bool value) async {
    if (value == fullscreen) return;
    fullscreen = value;
    notifyListeners();
    if (value) {
      await defaultEnterNativeFullscreen();
    } else {
      await defaultExitNativeFullscreen();
    }
  }

  Future<void> toggleFullscreen() => setFullscreen(!fullscreen);

  Future<void> _save(PlayerSettings s) async {
    try {
      await store.save(s);
    } on Object catch (e) {
      debugPrint('Could not save settings: $e');
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    engine.dispose();
    super.dispose();
  }
}
