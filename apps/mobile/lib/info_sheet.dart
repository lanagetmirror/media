import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:media_core/media_core.dart';

import 'main.dart';

/// Playback info: codec, hardware or software decoding, HDR format, audio
/// output and sample rate, dropped frames. Refreshes every second.
Future<void> showInfoSheet(BuildContext context, AppState app) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.black.withValues(alpha: 0.88),
    builder: (_) => _InfoSheet(app: app),
  );
}

class _InfoSheet extends StatefulWidget {
  const _InfoSheet({required this.app});

  final AppState app;

  @override
  State<_InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends State<_InfoSheet> {
  StreamSubscription<PlaybackInfo>? _sub;
  PlaybackInfo _info = const PlaybackInfo();

  @override
  void initState() {
    super.initState();
    _sub = widget.app.engine.infoStream().listen((i) {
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
    final settings = widget.app.engine.settings;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            for (final r in infoRows(_info))
              r.isHeader
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 4),
                      child: Text(r.label,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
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
                      ),
                    ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Force software decoding'),
              subtitle: const Text('Try this if the picture looks wrong'),
              value: settings.hardwareDecoding == HardwareDecoding.off,
              onChanged: (software) async {
                await widget.app.saveSettings(settings.copyWith(
                  hardwareDecoding:
                      software ? HardwareDecoding.off : HardwareDecoding.auto,
                ));
                if (mounted) setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }
}
