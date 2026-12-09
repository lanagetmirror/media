/// The playback engine both apps share: a thin wrapper around media_kit's
/// [Player] (libmpv) with the defaults this product needs.
library;

import 'dart:async';

import 'package:media_kit/media_kit.dart';

import 'playback_info.dart';
import 'probe.dart';
import 'settings.dart';

class PlaybackEngine {
  PlaybackEngine({PlayerSettings settings = const PlayerSettings()})
      : _settings = settings,
        player = Player(
          configuration: const PlayerConfiguration(
            title: 'Media Player',
            // Let libass draw subtitles into the picture so ASS/SSA styling,
            // effects and embedded fonts survive. The default Flutter widget
            // renderer strips them.
            libass: true,
            logLevel: MPVLogLevel.warn,
          ),
        ) {
    _ready = _configure();
  }

  /// Loads libmpv. Call once before creating an engine. [libmpv] is an
  /// optional path to the library (the apps bundle it; the headless
  /// checker passes it explicitly).
  static void ensureInitialized({String? libmpv}) =>
      MediaKit.ensureInitialized(libmpv: libmpv);

  final Player player;
  PlayerSettings _settings;
  late final Future<void> _ready;
  bool _muted = false;

  PlayerSettings get settings => _settings;
  NativePlayer get native => player.platform as NativePlayer;
  bool get muted => _muted;

  /// The `--hwdec` value for the current settings. `auto-safe` tries the
  /// platform's tested hardware decoder first (D3D11VA on Windows,
  /// MediaCodec on Android) and falls back to software automatically.
  static String hwdecFor(PlayerSettings s) =>
      s.hardwareDecoding == HardwareDecoding.auto ? 'auto-safe' : 'no';

  Future<void> _configure() async {
    final options = <String, String>{
      // Auto-load an external subtitle with (roughly) the same file name.
      'sub-auto': 'fuzzy',
      // Guess subtitle text encoding instead of assuming UTF-8.
      'sub-codepage': 'auto',
      // Deinterlace only when the stream says it is interlaced.
      'deinterlace': 'auto',
      // Keep playing past damaged sections instead of stopping.
      'demuxer-lavf-o': 'fflags=+discardcorrupt',
      'hr-seek': 'yes',
    };
    for (final e in options.entries) {
      await native.setProperty(e.key, e.value);
    }
    await applySettings(_settings);
  }

  Future<void> get ready => _ready;

  Future<void> applySettings(PlayerSettings s) async {
    _settings = s;
    await native.setProperty('hwdec', hwdecFor(s));
    await native.setProperty('audio-exclusive', s.exclusiveAudio ? 'yes' : 'no');
    await player.setVolume(s.volume);
  }

  Future<void> open(String path, {bool play = true}) async {
    await _ready;
    await player.open(Media(path), play: play);
  }

  Future<void> playOrPause() => player.playOrPause();

  Future<void> seek(Duration position) => player.seek(position);

  /// Relative seek, clamped to the file.
  Future<void> seekBy(Duration delta) async {
    final state = player.state;
    var target = state.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (state.duration > Duration.zero && target > state.duration) {
      target = state.duration;
    }
    await player.seek(target);
  }

  Future<void> setVolume(double volume) async {
    final v = volume.clamp(0, 100).toDouble();
    _settings = _settings.copyWith(volume: v);
    await player.setVolume(v);
    if (_muted && v > 0) await setMuted(false);
  }

  Future<void> changeVolume(double delta) =>
      setVolume(player.state.volume + delta);

  Future<void> setMuted(bool muted) async {
    _muted = muted;
    await native.setProperty('mute', muted ? 'yes' : 'no');
  }

  Future<void> toggleMute() => setMuted(!_muted);

  /// Reads every property the info panel needs, once.
  Future<PlaybackInfo> readInfo() async {
    final values = <String, String>{};
    for (final name in playbackInfoProperties) {
      values[name] = await native.getProperty(name);
    }
    return PlaybackInfo.fromProperties(values);
  }

  /// Emits fresh [PlaybackInfo] every [interval] until cancelled.
  Stream<PlaybackInfo> infoStream({
    Duration interval = const Duration(seconds: 1),
  }) async* {
    while (true) {
      yield await readInfo();
      await Future<void>.delayed(interval);
    }
  }

  Future<MediaProbe> probe() => MediaProbe.fromPlayer(native);

  Future<void> dispose() => player.dispose();
}
