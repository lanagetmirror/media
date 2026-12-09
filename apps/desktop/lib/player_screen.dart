import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_core/media_core.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'controls_bar.dart';
import 'info_panel.dart';
import 'player_controller.dart';

/// Keyboard shortcuts, also shown on the start screen.
const shortcutHelp = <(String, String)>[
  ('Space or K', 'Play / pause'),
  ('← / →', 'Back / forward 5 seconds'),
  ('J / L', 'Back / forward 10 seconds'),
  ('↑ / ↓', 'Volume up / down'),
  ('M', 'Mute'),
  (', / .', 'Previous / next frame (while paused)'),
  ('F or double-click', 'Full screen'),
  ('Esc', 'Leave full screen'),
  ('I', 'Playback info'),
  ('Ctrl+O', 'Open a file'),
];

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.controller});

  final PlayerController controller;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  static const _hideAfter = Duration(seconds: 3);

  PlayerController get c => widget.controller;
  final _focus = FocusNode();
  Timer? _hideTimer;
  bool _controlsVisible = true;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    c.addListener(_onChanged);
    _scheduleHide();
  }

  @override
  void dispose() {
    c.removeListener(_onChanged);
    _hideTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  void _wake() {
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _scheduleHide();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_hideAfter, () {
      if (mounted && c.engine.player.state.playing) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final ctrl = HardwareKeyboard.instance.isControlPressed;
    final repeat = event is KeyRepeatEvent;
    final e = c.engine;

    void act(void Function() f) {
      f();
      _wake();
    }

    if (ctrl && key == LogicalKeyboardKey.keyO) {
      if (!repeat) c.pickAndOpen();
      return KeyEventResult.handled;
    }
    switch (key) {
      case LogicalKeyboardKey.space:
      case LogicalKeyboardKey.keyK:
        if (!repeat) act(e.playOrPause);
      case LogicalKeyboardKey.arrowLeft:
        act(() => e.seekBy(const Duration(seconds: -5)));
      case LogicalKeyboardKey.arrowRight:
        act(() => e.seekBy(const Duration(seconds: 5)));
      case LogicalKeyboardKey.keyJ:
        act(() => e.seekBy(const Duration(seconds: -10)));
      case LogicalKeyboardKey.keyL:
        act(() => e.seekBy(const Duration(seconds: 10)));
      case LogicalKeyboardKey.arrowUp:
        act(() => c.changeVolume(5));
      case LogicalKeyboardKey.arrowDown:
        act(() => c.changeVolume(-5));
      case LogicalKeyboardKey.keyM:
        if (!repeat) act(c.toggleMute);
      case LogicalKeyboardKey.comma:
        act(() => c.frameStep(back: true));
      case LogicalKeyboardKey.period:
        act(c.frameStep);
      case LogicalKeyboardKey.keyF:
        if (!repeat) c.toggleFullscreen();
      case LogicalKeyboardKey.escape:
        c.setFullscreen(false);
      case LogicalKeyboardKey.keyI:
        if (!repeat) c.toggleInfo();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Future<void> _onDrop(DropDoneDetails details) async {
    setState(() => _dragging = false);
    final paths = details.files.map((f) => f.path).toList();
    // Open the first media file, then add any subtitle files dropped with it.
    final media = paths.where((p) => !isSubtitlePath(p)).firstOrNull;
    if (media != null) await c.open(media);
    for (final sub in paths.where(isSubtitlePath)) {
      await c.open(sub);
    }
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = c.currentPath != null;
    return Scaffold(
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: DropTarget(
          onDragEntered: (_) => setState(() => _dragging = true),
          onDragExited: (_) => setState(() => _dragging = false),
          onDragDone: _onDrop,
          child: MouseRegion(
            cursor: _controlsVisible || !hasFile
                ? MouseCursor.defer
                : SystemMouseCursors.none,
            onHover: (_) => _wake(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: hasFile ? c.engine.playOrPause : null,
                  onDoubleTap: c.toggleFullscreen,
                  child: Video(
                    controller: c.video,
                    controls: NoVideoControls,
                    fill: Colors.black,
                  ),
                ),
                if (!hasFile) _StartScreen(onOpen: c.pickAndOpen),
                if (c.error != null) _ErrorBanner(message: c.error!),
                if (c.showInfo)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: InfoPanel(controller: c),
                  ),
                if (hasFile)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      ignoring: !_controlsVisible,
                      child: AnimatedOpacity(
                        opacity: _controlsVisible ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: ControlsBar(controller: c),
                      ),
                    ),
                  ),
                if (_dragging) const _DropHint(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StartScreen extends StatelessWidget {
  const _StartScreen({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Drop a video or audio file here', style: text.headlineSmall),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.folder_open),
            label: const Text('Open file'),
          ),
          const SizedBox(height: 32),
          for (final (keys, action) in shortcutHelp)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 160,
                    child: Text(keys,
                        textAlign: TextAlign.right,
                        style: text.bodyMedium?.copyWith(color: Colors.white70)),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(width: 260, child: Text(action, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade900.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text("Couldn't play this file: $message"),
      ),
    );
  }
}

class _DropHint extends StatelessWidget {
  const _DropHint();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        color: Colors.deepPurple.withValues(alpha: 0.35),
        alignment: Alignment.center,
        child: Text('Drop to play',
            style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}
