import 'package:media_core/media_core.dart';
import 'package:test/test.dart';

void main() {
  group('hdrFormatOf', () {
    test('Dolby Vision profile wins over the base layer', () {
      expect(
        hdrFormatOf(gamma: 'pq', primaries: 'bt.2020', colormatrix: 'bt.2020-ncl', dolbyVisionProfile: 8),
        'Dolby Vision Profile 8',
      );
    });
    test('HDR10, HLG and SDR', () {
      expect(hdrFormatOf(gamma: 'pq', primaries: 'bt.2020', colormatrix: ''), 'HDR10');
      expect(hdrFormatOf(gamma: 'hlg', primaries: 'bt.2020', colormatrix: ''), 'HLG');
      expect(hdrFormatOf(gamma: 'bt.1886', primaries: 'bt.709', colormatrix: 'bt.709'), 'SDR');
    });
    test('mpv dolbyvision matrix without a profile', () {
      expect(hdrFormatOf(gamma: 'pq', primaries: 'bt.2020', colormatrix: 'dolbyvision'), 'Dolby Vision');
    });
  });

  test('bitDepthOf', () {
    expect(bitDepthOf('yuv420p'), 8);
    expect(bitDepthOf('yuv420p10'), 10);
    expect(bitDepthOf('yuv420p10le'), 10);
    expect(bitDepthOf('p010'), 10);
    expect(bitDepthOf('nv12'), 8);
    expect(bitDepthOf(''), isNull);
  });

  group('PlaybackInfo.fromProperties', () {
    test('hardware decoding with resampled audio', () {
      final info = PlaybackInfo.fromProperties({
        'video-format': 'hevc',
        'hwdec-current': 'd3d11va',
        'video-params/pixelformat': 'p010',
        'video-params/gamma': 'pq',
        'video-params/primaries': 'bt.2020',
        'audio-codec-name': 'flac',
        'audio-params/samplerate': '96000',
        'audio-out-params/samplerate': '48000',
        'audio-out-params/format': 'floatp',
        'current-ao': 'wasapi',
        'frame-drop-count': '3',
      });
      expect(info.decoder, DecoderKind.hardware);
      expect(info.hwdecApi, 'd3d11va');
      expect(info.bitDepth, 10);
      expect(info.hdrFormat, 'HDR10');
      expect(info.isResampled, isTrue);
      expect(info.passthrough, isFalse);
      expect(info.droppedFrames, 3);
    });

    test('software decoding when hwdec-current is "no"', () {
      final info = PlaybackInfo.fromProperties({'video-format': 'h264', 'hwdec-current': 'no'});
      expect(info.decoder, DecoderKind.software);
      expect(info.hwdecApi, isEmpty);
    });

    test('audio-only file has no decoder or HDR label', () {
      final info = PlaybackInfo.fromProperties({'audio-codec-name': 'flac'});
      expect(info.decoder, DecoderKind.none);
      expect(info.hdrFormat, isEmpty);
      expect(info.hasAudio, isTrue);
    });

    test('passthrough is never reported as resampled', () {
      final info = PlaybackInfo.fromProperties({
        'audio-codec-name': 'truehd',
        'audio-params/samplerate': '48000',
        'audio-out-params/samplerate': '192000',
        'audio-out-params/format': 'spdif-truehd',
      });
      expect(info.passthrough, isTrue);
      expect(info.isResampled, isFalse);
    });
  });
}
