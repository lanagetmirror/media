import 'package:flutter_test/flutter_test.dart';
import 'package:media_core/media_core.dart';
import 'package:media_desktop/info_panel.dart';

void main() {
  test('info rows flag resampling and name the decoder', () {
    final rows = infoRows(PlaybackInfo.fromProperties({
      'video-format': 'hevc',
      'hwdec-current': 'd3d11va',
      'audio-codec-name': 'flac',
      'audio-params/samplerate': '96000',
      'audio-out-params/samplerate': '48000',
    }));
    String value(String label) => rows.firstWhere((r) => r.label == label).value;
    expect(value('Decoder'), 'Hardware (d3d11va)');
    expect(value('Sample rate'), contains('resampled'));
  });
}
