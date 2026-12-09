import 'package:flutter_test/flutter_test.dart';
import 'package:media_core/media_core.dart';

void main() {
  test('Android-specific decoder names read correctly', () {
    final rows = infoRows(PlaybackInfo.fromProperties({
      'video-format': 'h264',
      'hwdec-current': 'mediacodec',
      'video-params/pixelformat': 'yuv420p10',
    }));
    expect(rows.firstWhere((r) => r.label == 'Decoder').value, 'Hardware (mediacodec)');
    expect(rows.firstWhere((r) => r.label == 'Codec').value, 'H.264 · 10-bit');
  });
}
