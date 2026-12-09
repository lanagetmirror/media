import 'package:material_ui/material_ui.dart';

import 'player_controller.dart';

/// Bottom bar: seek slider, play/pause, volume, open, info, full screen.
class ControlsBar extends StatefulWidget {
  const ControlsBar({super.key, required this.controller});

  final PlayerController controller;

  @override
  State<ControlsBar> createState() => _ControlsBarState();
}

class _ControlsBarState extends State<ControlsBar> {
  /// While the user drags the seek slider, show their position instead of
  /// the player's, and seek once when they let go.
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final player = c.engine.player;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black87, Colors.transparent],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreamBuilder<Duration>(
            stream: player.stream.position,
            initialData: player.state.position,
            builder: (context, snapshot) {
              final duration = player.state.duration;
              final max = duration.inMilliseconds.toDouble();
              final pos = (_dragValue ??
                      snapshot.data!.inMilliseconds.toDouble())
                  .clamp(0.0, max > 0 ? max : 0.0);
              return Row(
                children: [
                  Text(_format(Duration(milliseconds: pos.round()))),
                  Expanded(
                    child: Slider(
                      value: pos,
                      max: max > 0 ? max : 1,
                      onChanged: max > 0
                          ? (v) => setState(() => _dragValue = v)
                          : null,
                      onChangeEnd: (v) {
                        c.engine.seek(Duration(milliseconds: v.round()));
                        setState(() => _dragValue = null);
                      },
                    ),
                  ),
                  Text(_format(duration)),
                ],
              );
            },
          ),
          Row(
            children: [
              StreamBuilder<bool>(
                stream: player.stream.playing,
                initialData: player.state.playing,
                builder: (context, snapshot) => IconButton(
                  tooltip: 'Play / pause (Space)',
                  iconSize: 32,
                  icon: Icon(snapshot.data! ? Icons.pause : Icons.play_arrow),
                  onPressed: c.engine.playOrPause,
                ),
              ),
              IconButton(
                tooltip: 'Back 10 seconds (J)',
                icon: const Icon(Icons.replay_10),
                onPressed: () => c.engine.seekBy(const Duration(seconds: -10)),
              ),
              IconButton(
                tooltip: 'Forward 10 seconds (L)',
                icon: const Icon(Icons.forward_10),
                onPressed: () => c.engine.seekBy(const Duration(seconds: 10)),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Mute (M)',
                icon: Icon(c.engine.muted ? Icons.volume_off : Icons.volume_up),
                onPressed: c.toggleMute,
              ),
              SizedBox(
                width: 140,
                child: StreamBuilder<double>(
                  stream: player.stream.volume,
                  initialData: player.state.volume,
                  builder: (context, snapshot) => Slider(
                    value: snapshot.data!.clamp(0, 100),
                    max: 100,
                    onChanged: c.setVolume,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Open file (Ctrl+O)',
                icon: const Icon(Icons.folder_open),
                onPressed: c.pickAndOpen,
              ),
              IconButton(
                tooltip: 'Playback info (I)',
                isSelected: c.showInfo,
                icon: const Icon(Icons.info_outline),
                onPressed: c.toggleInfo,
              ),
              IconButton(
                tooltip: 'Full screen (F)',
                icon: Icon(c.fullscreen ? Icons.fullscreen_exit : Icons.fullscreen),
                onPressed: c.toggleFullscreen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _format(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}
