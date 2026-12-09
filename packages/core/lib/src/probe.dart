/// Format probing: what is inside a file (container, tracks, codecs).
///
/// libmpv already opens the file to play it, so probing reads the same
/// track list mpv built instead of running a second demuxer.
library;

import 'package:media_kit/media_kit.dart';

enum TrackKind { video, audio, subtitle }

class TrackInfo {
  const TrackInfo({
    required this.id,
    required this.kind,
    required this.codec,
    this.codecDescription = '',
    this.language = '',
    this.title = '',
    this.isDefault = false,
    this.isExternal = false,
    this.channels,
    this.sampleRate,
    this.width,
    this.height,
    this.fps,
    this.dolbyVisionProfile,
  });

  final int id;
  final TrackKind kind;

  /// FFmpeg codec name, e.g. `hevc`, `truehd`, `ass`.
  final String codec;
  final String codecDescription;
  final String language;
  final String title;
  final bool isDefault;
  final bool isExternal;
  final int? channels;
  final int? sampleRate;
  final int? width;
  final int? height;
  final double? fps;
  final int? dolbyVisionProfile;

  /// Plain-words label such as "English · Dolby TrueHD · 7.1".
  String get label {
    final parts = <String>[
      if (language.isNotEmpty) language,
      friendlyCodecName(codec),
      if (kind == TrackKind.audio && channels != null) channelLayoutName(channels!),
      if (kind == TrackKind.video && width != null && height != null)
        '${width}x$height',
      if (title.isNotEmpty) title,
      if (isExternal) 'external file',
    ];
    return parts.join(' · ');
  }

  @override
  String toString() => '${kind.name}#$id $label';
}

class MediaProbe {
  const MediaProbe({
    required this.container,
    required this.duration,
    required this.tracks,
  });

  final String container;
  final Duration? duration;
  final List<TrackInfo> tracks;

  Iterable<TrackInfo> get videoTracks =>
      tracks.where((t) => t.kind == TrackKind.video);
  Iterable<TrackInfo> get audioTracks =>
      tracks.where((t) => t.kind == TrackKind.audio);
  Iterable<TrackInfo> get subtitleTracks =>
      tracks.where((t) => t.kind == TrackKind.subtitle);

  /// Reads the probe from a player that has already loaded a file.
  static Future<MediaProbe> fromPlayer(NativePlayer native) async {
    Future<String> g(String name) => native.getProperty(name);
    final count = int.tryParse(await g('track-list/count')) ?? 0;
    final tracks = <TrackInfo>[];
    for (var n = 0; n < count; n++) {
      final base = 'track-list/$n';
      final kind = switch (await g('$base/type')) {
        'video' => TrackKind.video,
        'audio' => TrackKind.audio,
        'sub' => TrackKind.subtitle,
        _ => null,
      };
      if (kind == null) continue;
      // Cover art in audio files shows up as an "albumart" video track.
      if (kind == TrackKind.video && await g('$base/albumart') == 'yes') {
        continue;
      }
      tracks.add(TrackInfo(
        id: int.tryParse(await g('$base/id')) ?? n,
        kind: kind,
        codec: await g('$base/codec'),
        codecDescription: await g('$base/codec-desc'),
        language: await g('$base/lang'),
        title: await g('$base/title'),
        isDefault: await g('$base/default') == 'yes',
        isExternal: await g('$base/external') == 'yes',
        channels: int.tryParse(await g('$base/demux-channel-count')),
        sampleRate: int.tryParse(await g('$base/demux-samplerate')),
        width: int.tryParse(await g('$base/demux-w')),
        height: int.tryParse(await g('$base/demux-h')),
        fps: double.tryParse(await g('$base/demux-fps')),
        dolbyVisionProfile:
            int.tryParse(await g('$base/dolby-vision-profile')),
      ));
    }
    final seconds = double.tryParse(await g('duration'));
    return MediaProbe(
      container: await g('file-format'),
      duration: seconds == null
          ? null
          : Duration(microseconds: (seconds * 1e6).round()),
      tracks: tracks,
    );
  }
}

/// Human names for FFmpeg codec ids. Falls back to the upper-cased id.
String friendlyCodecName(String codec) {
  const names = {
    'h264': 'H.264',
    'hevc': 'HEVC',
    'av1': 'AV1',
    'vp8': 'VP8',
    'vp9': 'VP9',
    'mpeg2video': 'MPEG-2',
    'mpeg4': 'MPEG-4 Part 2',
    'msmpeg4v3': 'DivX 3',
    'vc1': 'VC-1',
    'wmv3': 'WMV 9',
    'wmv2': 'WMV 8',
    'aac': 'AAC',
    'mp3': 'MP3',
    'mp3float': 'MP3',
    'opus': 'Opus',
    'vorbis': 'Vorbis',
    'flac': 'FLAC',
    'alac': 'ALAC',
    'ape': "Monkey's Audio",
    'wavpack': 'WavPack',
    'tta': 'TTA',
    'dsd_lsbf': 'DSD',
    'dsd_msbf': 'DSD',
    'dsd_lsbf_planar': 'DSD',
    'dsd_msbf_planar': 'DSD',
    'ac3': 'Dolby Digital',
    'eac3': 'Dolby Digital Plus',
    'truehd': 'Dolby TrueHD',
    'dts': 'DTS',
    'mlp': 'MLP',
    'subrip': 'SRT',
    'webvtt': 'WebVTT',
    'ass': 'ASS',
    'ssa': 'SSA',
    'hdmv_pgs_subtitle': 'PGS',
    'dvd_subtitle': 'VobSub',
    'mov_text': 'MP4 text',
  };
  if (codec.startsWith('pcm_')) return 'PCM';
  return names[codec] ?? codec.toUpperCase();
}

String channelLayoutName(int channels) => switch (channels) {
      1 => 'mono',
      2 => 'stereo',
      6 => '5.1',
      8 => '7.1',
      _ => '$channels ch',
    };
