import 'dart:io';

import 'package:media_core/media_core.dart';
import 'package:test/test.dart';

void main() {
  test('settings round-trip through the JSON file', () async {
    final dir = await Directory.systemTemp.createTemp('settings');
    final store = SettingsStore(File('${dir.path}/sub/settings.json'));
    expect((await store.load()).volume, 100);
    await store.save(const PlayerSettings(
      hardwareDecoding: HardwareDecoding.off,
      volume: 42,
      exclusiveAudio: true,
      lastFolder: r'C:\Videos',
    ));
    final loaded = await store.load();
    expect(loaded.hardwareDecoding, HardwareDecoding.off);
    expect(loaded.volume, 42);
    expect(loaded.exclusiveAudio, isTrue);
    expect(loaded.lastFolder, r'C:\Videos');
    await dir.delete(recursive: true);
  });

  test('a damaged settings file falls back to defaults', () async {
    final dir = await Directory.systemTemp.createTemp('settings');
    final file = File('${dir.path}/settings.json')..writeAsStringSync('{not json');
    expect((await SettingsStore(file).load()).hardwareDecoding, HardwareDecoding.auto);
    await dir.delete(recursive: true);
  });
}
