import 'package:media_core/media_core.dart';
import 'package:test/test.dart';

void main() {
  test('recognises playable and subtitle files', () {
    expect(isPlayablePath(r'C:\Movies\Film.MKV'), isTrue);
    expect(isPlayablePath('/music/track.dsf'), isTrue);
    expect(isPlayablePath('notes.txt'), isFalse);
    expect(isSubtitlePath('Film.en.ass'), isTrue);
  });

  test('track labels read in plain words', () {
    const t = TrackInfo(id: 1, kind: TrackKind.audio, codec: 'truehd', language: 'eng', channels: 8);
    expect(t.label, 'eng · Dolby TrueHD · 7.1');
  });
}
