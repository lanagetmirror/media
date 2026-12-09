import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_core/media_core.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'info_sheet.dart';
import 'main.dart';
import 'platform.dart';

/// Full-screen player with gestures and fading controls.
class PlayerPage extends StatefulWidget {
  const PlayerPage({
    super.key,
    required this.app,
    required this.uri,
    required this.title,
  });

  final AppState app;
  final String uri;
  final String title;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

enum _Drag { none, seek, volume, brightness }

class _PlayerPageState extends State<PlayerPage> {
  static const _hideAfter = Duration(seconds: 3);
  static const _skip = Duration(seconds: 10);

  PlaybackEngine get engine => widget.app.engine;

  final _subs = <StreamSubscription<Object?>>[];
  Timer? _hideTimer;
  Timer? _bubbleTimer;
  bool _controlsVisible = true;
  String? _error;
  String? _bubble;
  bool _hasVideo = true;

  // Gesture state.
  _Drag _drag = _Drag.none;
  Offset _dragStart = Offset.zero;
  Duration _seekFrom = Duration.zero;
  Duration _seekTarget = Duration.zero;
  double _volumeFrom = 100;
  double _brightnessFrom = 0.5;
  double? _brightness;
  double? _sliderDrag;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _subs.add(engine.player.stream.error.listen((e) {
      if (mounted) setState(() => _error = e);
    }));
    _subs.add(engine.player.stream.playing.listen((playing) {
      AndroidPlatform.keepScreenOn(playing);
      if (playing) _scheduleHide();
    }));
    _subs.add(engine.player.stream.videoParams.listen((p) {
      final w = p.dw ?? 0, h = p.dh ?? 0;
      if (w > 0 && h > 0) {
        // Landscape videos play in landscape; portrait ones may rotate freely.
        SystemChrome.setPreferredOrientations(w >= h
            ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
            : []);
      }
    }));
    _subs.add(engine.player.stream.tracks.listen((t) {
      final hasVideo = t.video.any((v) => v.id != 'auto' && v.id != 'no');
      if (mounted && hasVideo != _hasVideo) setState(() => _hasVideo = hasVideo);
    }));
    engine.open(widget.uri);
    _scheduleHide();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _hideTimer?.cancel();
    _bubbleTimer?.cancel();
    engine.player.stop();
    AndroidPlatform.keepScreenOn(false);
    AndroidPlatform.setBrightness(-1);
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_hideAfter, () {
      if (mounted && engine.player.state.playing) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _scheduleHide();
  }

  void _showBubble(String text, {bool sticky = false}) {
    _bubbleTimer?.cancel();
    setState(() => _bubble = text);
    if (!sticky) {
      _bubbleTimer = Timer(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _bubble = null);
      });
    }
  }

  // ---- Gestures ----

  void _onDoubleTapDown(TapDownDetails d) {
    final width = context.size?.width ?? 1;
    final x = d.localPosition.dx / width;
    if (x < 1 / 3) {
      engine.seekBy(-_skip);
      _showBubble('− 10 s');
    } else if (x > 2 / 3) {
      engine.seekBy(_skip);
      _showBubble('+ 10 s');
    } else {
      engine.playOrPause();
    }
  }

  void _onPanStart(DragStartDetails d) {
    _dragStart = d.localPosition;
    _drag = _Drag.none;
  }

  Future<void> _onPanUpdate(DragUpdateDetails d) async {
    final size = context.size ?? const Size(1, 1);
    final delta = d.localPosition - _dragStart;
    if (_drag == _Drag.none) {
      if (delta.distance < 16) return;
      if (delta.dx.abs() > delta.dy.abs()) {
        _drag = _Drag.seek;
        _seekFrom = engine.player.state.position;
      } else if (_dragStart.dx > size.width / 2) {
        _drag = _Drag.volume;
        _volumeFrom = engine.player.state.volume;
      } else {
        _drag = _Drag.brightness;
        _brightnessFrom = _brightness ?? await AndroidPlatform.getBrightness();
      }
    }
    switch (_drag) {
      case _Drag.seek:
        // A full-width swipe moves 90 seconds.
        final offset = Duration(milliseconds: (delta.dx / size.width * 90000).round());
        final duration = engine.player.state.duration;
        var target = _seekFrom + offset;
        if (target < Duration.zero) target = Duration.zero;
        if (duration > Duration.zero && target > duration) target = duration;
        _seekTarget = target;
        final sign = offset.isNegative ? '−' : '+';
        _showBubble('${_fmt(target)}  ($sign${offset.inSeconds.abs()} s)', sticky: true);
      case _Drag.volume:
        final v = (_volumeFrom - delta.dy / size.height * 150).clamp(0.0, 100.0);
        engine.setVolume(v);
        _showBubble('Volume ${v.round()}%');
      case _Drag.brightness:
        final b = (_brightnessFrom - delta.dy / size.height * 1.5).clamp(0.01, 1.0);
        _brightness = b;
        AndroidPlatform.setBrightness(b);
        _showBubble('Brightness ${(b * 100).round()}%');
      case _Drag.none:
        break;
    }
  }

  void _onPanEnd(DragEndDetails d) {
    if (_drag == _Drag.seek) {
      engine.seek(_seekTarget);
      _showBubble(_fmt(_seekTarget));
    } else if (_drag == _Drag.volume) {
      widget.app.saveSettings(engine.settings);
    }
    _drag = _Drag.none;
  }

  // ---- UI ----

  @override
  Widget build(BuildContext context) {
    final player = engine.player;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Video(
            controller: widget.app.video,
            controls: NoVideoControls,
            fill: Colors.black,
          ),
          if (!_hasVideo)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.music_note, size: 96, color: Colors.white54),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(widget.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                ],
              ),
            ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleControls,
            onDoubleTapDown: _onDoubleTapDown,
            onDoubleTap: () {},
            onPanStart: _onPanStart,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
          ),
          if (_bubble != null)
            Center(
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(_bubble!, style: const TextStyle(fontSize: 20)),
                ),
              ),
            ),
          if (_error != null)
            Align(
              alignment: Alignment.topCenter,
              child: SafeArea(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade900.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text("Couldn't play this file: $_error"),
                ),
              ),
            ),
          IgnorePointer(
            ignoring: !_controlsVisible,
            child: AnimatedOpacity(
              opacity: _controlsVisible ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: _controls(player),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(Player player) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black54, Colors.transparent, Colors.transparent, Colors.black87],
          stops: [0, 0.25, 0.65, 1],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Top bar: back, title, info.
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Text(widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: 'Playback info',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => showInfoSheet(context, widget.app),
                ),
              ],
            ),
            const Spacer(),
            // Centre: skip back, play/pause, skip forward.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 40,
                  icon: const Icon(Icons.replay_10),
                  onPressed: () => engine.seekBy(-_skip),
                ),
                const SizedBox(width: 32),
                StreamBuilder<bool>(
                  stream: player.stream.playing,
                  initialData: player.state.playing,
                  builder: (context, s) => IconButton(
                    iconSize: 64,
                    icon: Icon(s.data! ? Icons.pause_circle : Icons.play_circle),
                    onPressed: () {
                      engine.playOrPause();
                      _scheduleHide();
                    },
                  ),
                ),
                const SizedBox(width: 32),
                IconButton(
                  iconSize: 40,
                  icon: const Icon(Icons.forward_10),
                  onPressed: () => engine.seekBy(_skip),
                ),
              ],
            ),
            const Spacer(),
            // Bottom: time and seek bar.
            StreamBuilder<Duration>(
              stream: player.stream.position,
              initialData: player.state.position,
              builder: (context, s) {
                final max = player.state.duration.inMilliseconds.toDouble();
                final pos = (_sliderDrag ?? s.data!.inMilliseconds.toDouble())
                    .clamp(0.0, max > 0 ? max : 0.0);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(_fmt(Duration(milliseconds: pos.round()))),
                      Expanded(
                        child: Slider(
                          value: pos,
                          max: max > 0 ? max : 1,
                          onChanged: max > 0
                              ? (v) {
                                  setState(() => _sliderDrag = v);
                                  _scheduleHide();
                                }
                              : null,
                          onChangeEnd: (v) {
                            engine.seek(Duration(milliseconds: v.round()));
                            setState(() => _sliderDrag = null);
                          },
                        ),
                      ),
                      Text(_fmt(player.state.duration)),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _fmt(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}
