/// The playback info panel's content in plain words, shared by both apps
/// so the desktop and Android panels always say the same thing.
library;

import 'playback_info.dart';
import 'probe.dart';

class InfoRow {
  const InfoRow(this.label, [this.value = '', this.warning = false])
      : isHeader = value == '' && !warning;
  final String label;
  final String value;
  final bool warning;
  final bool isHeader;
}

List<InfoRow> infoRows(PlaybackInfo i) {
  String hz(int? v) => v == null ? '?' : '${(v / 1000).toStringAsFixed(v % 1000 == 0 ? 0 : 1)} kHz';
  final rows = <InfoRow>[
    InfoRow('File'),
    InfoRow('Name', i.fileName.isEmpty ? '-' : i.fileName),
    InfoRow('Container', i.container.isEmpty ? '-' : i.container),
  ];
  if (i.hasVideo) {
    rows.addAll([
      InfoRow('Video'),
      InfoRow('Codec', friendlyCodecName(i.videoCodec) +
          (i.bitDepth != null ? ' · ${i.bitDepth}-bit' : '')),
      InfoRow(
        'Decoder',
        i.decoder == DecoderKind.hardware
            ? 'Hardware (${i.hwdecApi})'
            : 'Software',
      ),
      if (i.width != null)
        InfoRow('Resolution', '${i.width}x${i.height}'
            '${i.fps != null ? ' · ${i.fps!.toStringAsFixed(3)} fps' : ''}'),
      InfoRow('HDR', i.hdrFormat),
      if (i.colorDetails.isNotEmpty) InfoRow('Colour', i.colorDetails),
      InfoRow(
        'Dropped frames',
        '${i.droppedFrames} output · ${i.decoderDroppedFrames} decoder',
        i.droppedFrames + i.decoderDroppedFrames > 0,
      ),
    ]);
  }
  if (i.hasAudio) {
    rows.addAll([
      InfoRow('Audio'),
      InfoRow('Codec', '${friendlyCodecName(i.audioCodec)}'
          '${i.audioChannels.isNotEmpty ? ' · ${i.audioChannels}' : ''}'),
      InfoRow('Output', [
        i.audioOutput.isEmpty ? '-' : i.audioOutput,
        if (i.exclusive) 'exclusive',
        if (i.passthrough) 'passthrough',
      ].join(' · ')),
      InfoRow(
        'Sample rate',
        i.isResampled
            ? '${hz(i.sourceSampleRate)} → ${hz(i.outputSampleRate)} (resampled)'
            : hz(i.sourceSampleRate),
        i.isResampled,
      ),
    ]);
  }
  return rows;
}
