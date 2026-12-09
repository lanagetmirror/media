import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:media_core/media_core.dart';

import 'player_controller.dart';

/// "How is this file playing?" panel. Refreshes once a second.
class InfoPanel extends StatefulWidget {
  const InfoPanel({super.key, required this.controller});

  final PlayerController controller;

  @override
  State<InfoPanel> createState() => _InfoPanelState();
}

class _InfoPanelState extends State<InfoPanel> {
  StreamSubscription<PlaybackInfo>? _sub;
  PlaybackInfo _info = const PlaybackInfo();

  @override
  void initState() {
    super.initState();
    _sub = widget.controller.engine.infoStream().listen((i) {
      if (mounted) setState(() => _info = i);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Container(
      width: 360,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 13),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...infoRows(_info).map((r) => r.isHeader
                ? Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Text(r.label,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(r.label,
                            style: const TextStyle(color: Colors.white70)),
                      ),
                      Expanded(
                        child: Text(r.value,
                            style: TextStyle(
                                color: r.warning ? Colors.amber : null)),
                      ),
                    ],
                  )),
            const SizedBox(height: 8),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Force software decoding'),
              value: c.settings.hardwareDecoding == HardwareDecoding.off,
              onChanged: c.setSoftwareDecoding,
            ),
          ],
        ),
      ),
    );
  }
}
