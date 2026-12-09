/// What the player is doing right now, in a form the info panel can show.
///
/// Built from libmpv properties by [PlaybackInfo.fromProperties], which is
/// pure so it can be unit-tested without a real player.
library;

/// The libmpv properties the info panel reads. Missing ones come back empty.
const List<String> playbackInfoProperties = [
  'filename',
  'file-format',
  // Video
  'video-format',
  'video-codec',
  'hwdec-current',
  'video-params/w',
  'video-params/h',
  'video-params/pixelformat',
  'video-params/hw-pixelformat',
  'video-params/gamma',
  'video-params/primaries',
  'video-params/colormatrix',
  'video-params/sig-peak',
  'current-tracks/video/dolby-vision-profile',
  'current-tracks/video/dolby-vision-level',
  'container-fps',
  'estimated-vf-fps',
  'frame-drop-count',
  'decoder-frame-drop-count',
  // Audio
  'audio-codec-name',
  'audio-codec',
  'audio-params/format',
  'audio-params/samplerate',
  'audio-params/channel-count',
  'audio-params/hr-channels',
  'audio-out-params/format',
  'audio-out-params/samplerate',
  'audio-out-params/channel-count',
  'current-ao',
  'audio-device',
  'audio-exclusive',
];

enum DecoderKind { hardware, software, none }

class PlaybackInfo {
  const PlaybackInfo({
    this.fileName = '',
    this.container = '',
    this.videoCodec = '',
    this.videoCodecLong = '',
    this.decoder = DecoderKind.none,
    this.hwdecApi = '',
    this.width,
    this.height,
    this.pixelFormat = '',
    this.bitDepth,
    this.fps,
    this.hdrFormat = '',
    this.dolbyVisionProfile,
    this.colorDetails = '',
    this.audioCodec = '',
    this.audioCodecLong = '',
    this.audioChannels = '',
    this.sourceSampleRate,
    this.outputSampleRate,
    this.sourceSampleFormat = '',
    this.outputSampleFormat = '',
    this.audioOutput = '',
    this.audioDevice = '',
    this.exclusive = false,
    this.passthrough = false,
    this.droppedFrames = 0,
    this.decoderDroppedFrames = 0,
  });

  final String fileName;
  final String container;

  final String videoCodec;
  final String videoCodecLong;
  final DecoderKind decoder;

  /// e.g. `d3d11va`, `mediacodec`. Empty for software decoding.
  final String hwdecApi;
  final int? width;
  final int? height;
  final String pixelFormat;
  final int? bitDepth;
  final double? fps;

  /// `SDR`, `HDR10`, `HLG`, `Dolby Vision Profile 5`, ... Empty with no video.
  final String hdrFormat;
  final int? dolbyVisionProfile;
  final String colorDetails;

  final String audioCodec;
  final String audioCodecLong;
  final String audioChannels;
  final int? sourceSampleRate;
  final int? outputSampleRate;
  final String sourceSampleFormat;
  final String outputSampleFormat;

  /// Audio output driver, e.g. `wasapi`.
  final String audioOutput;
  final String audioDevice;
  final bool exclusive;
  final bool passthrough;

  /// Frames the video output had to drop (late frames).
  final int droppedFrames;

  /// Frames the decoder skipped to keep up.
  final int decoderDroppedFrames;

  bool get hasVideo => videoCodec.isNotEmpty;
  bool get hasAudio => audioCodec.isNotEmpty;

  /// True when the system output runs at a different sample rate than the
  /// file, i.e. the audio is being resampled.
  bool get isResampled =>
      !passthrough &&
      sourceSampleRate != null &&
      outputSampleRate != null &&
      sourceSampleRate != outputSampleRate;

  factory PlaybackInfo.fromProperties(Map<String, String> p) {
    String s(String key) => (p[key] ?? '').trim();
    int? i(String key) => int.tryParse(s(key));
    double? d(String key) => double.tryParse(s(key));

    final hwdec = s('hwdec-current');
    final videoCodec = s('video-format');
    final DecoderKind decoder;
    if (videoCodec.isEmpty) {
      decoder = DecoderKind.none;
    } else if (hwdec.isEmpty || hwdec == 'no') {
      decoder = DecoderKind.software;
    } else {
      decoder = DecoderKind.hardware;
    }

    final pixfmt = s('video-params/pixelformat');
    final gamma = s('video-params/gamma');
    final primaries = s('video-params/primaries');
    final matrix = s('video-params/colormatrix');
    final dvProfile = i('current-tracks/video/dolby-vision-profile');

    final outFormat = s('audio-out-params/format');
    final passthrough = outFormat.startsWith('spdif');

    return PlaybackInfo(
      fileName: s('filename'),
      container: s('file-format'),
      videoCodec: videoCodec,
      videoCodecLong: s('video-codec'),
      decoder: decoder,
      hwdecApi: decoder == DecoderKind.hardware ? hwdec : '',
      width: i('video-params/w'),
      height: i('video-params/h'),
      pixelFormat: pixfmt,
      bitDepth: bitDepthOf(pixfmt),
      fps: d('estimated-vf-fps') ?? d('container-fps'),
      hdrFormat: videoCodec.isEmpty
          ? ''
          : hdrFormatOf(
              gamma: gamma,
              primaries: primaries,
              colormatrix: matrix,
              dolbyVisionProfile: dvProfile,
            ),
      dolbyVisionProfile: dvProfile,
      colorDetails: [primaries, gamma, matrix]
          .where((e) => e.isNotEmpty)
          .join(' / '),
      audioCodec: s('audio-codec-name'),
      audioCodecLong: s('audio-codec'),
      audioChannels: s('audio-params/hr-channels').isNotEmpty
          ? s('audio-params/hr-channels')
          : s('audio-params/channel-count'),
      sourceSampleRate: i('audio-params/samplerate'),
      outputSampleRate: i('audio-out-params/samplerate'),
      sourceSampleFormat: s('audio-params/format'),
      outputSampleFormat: outFormat,
      audioOutput: s('current-ao'),
      audioDevice: s('audio-device'),
      exclusive: s('audio-exclusive') == 'yes',
      passthrough: passthrough,
      droppedFrames: i('frame-drop-count') ?? 0,
      decoderDroppedFrames: i('decoder-frame-drop-count') ?? 0,
    );
  }
}

/// Plain-language HDR label from mpv's colour properties.
String hdrFormatOf({
  required String gamma,
  required String primaries,
  required String colormatrix,
  int? dolbyVisionProfile,
}) {
  if (dolbyVisionProfile != null && dolbyVisionProfile > 0) {
    return 'Dolby Vision Profile $dolbyVisionProfile';
  }
  if (colormatrix == 'dolbyvision') return 'Dolby Vision';
  if (gamma == 'pq') return primaries == 'bt.2020' ? 'HDR10' : 'HDR (PQ)';
  if (gamma == 'hlg') return 'HLG';
  return 'SDR';
}

/// Bits per colour sample from an FFmpeg/mpv pixel format name, e.g.
/// `yuv420p10` -> 10, `p010` -> 10, `nv12` -> 8.
int? bitDepthOf(String pixfmt) {
  if (pixfmt.isEmpty) return null;
  final f = pixfmt.toLowerCase();
  if (f == 'p010' || f == 'p210' || f == 'p410') return 10;
  if (f == 'p016' || f == 'p216' || f == 'p416') return 16;
  if (f == 'y210' || f == 'y410' || f == 'x2rgb10' || f == 'x2bgr10') return 10;
  final m = RegExp(r'p(9|10|12|14|16)(le|be)?$').firstMatch(f);
  if (m != null) return int.parse(m.group(1)!);
  return 8;
}
