/// Player settings shared by both apps, saved as a small JSON file.
library;

import 'dart:convert';
import 'dart:io';

enum HardwareDecoding {
  /// Use the GPU when it can decode the file, otherwise fall back to software.
  auto,

  /// Always decode on the CPU. Useful to rule out driver problems.
  off,
}

class PlayerSettings {
  const PlayerSettings({
    this.hardwareDecoding = HardwareDecoding.auto,
    this.volume = 100,
    this.exclusiveAudio = false,
    this.lastFolder,
  });

  final HardwareDecoding hardwareDecoding;

  /// 0 to 100.
  final double volume;

  /// WASAPI exclusive mode on Windows (bit-perfect output). Off by default
  /// because it silences every other app while the player runs.
  final bool exclusiveAudio;

  /// Folder the file picker opens in next time.
  final String? lastFolder;

  PlayerSettings copyWith({
    HardwareDecoding? hardwareDecoding,
    double? volume,
    bool? exclusiveAudio,
    String? lastFolder,
  }) =>
      PlayerSettings(
        hardwareDecoding: hardwareDecoding ?? this.hardwareDecoding,
        volume: volume ?? this.volume,
        exclusiveAudio: exclusiveAudio ?? this.exclusiveAudio,
        lastFolder: lastFolder ?? this.lastFolder,
      );

  Map<String, Object?> toJson() => {
        'hardwareDecoding': hardwareDecoding.name,
        'volume': volume,
        'exclusiveAudio': exclusiveAudio,
        'lastFolder': lastFolder,
      };

  factory PlayerSettings.fromJson(Map<String, Object?> json) {
    const d = PlayerSettings();
    return PlayerSettings(
      hardwareDecoding: HardwareDecoding.values.firstWhere(
        (e) => e.name == json['hardwareDecoding'],
        orElse: () => d.hardwareDecoding,
      ),
      volume: ((json['volume'] as num?) ?? d.volume).toDouble().clamp(0, 100),
      exclusiveAudio: json['exclusiveAudio'] as bool? ?? d.exclusiveAudio,
      lastFolder: json['lastFolder'] as String?,
    );
  }
}

/// Loads and saves [PlayerSettings] to one JSON file.
class SettingsStore {
  SettingsStore(this.file);

  /// `%APPDATA%\MediaPlayer\settings.json` on Windows, `~/.config/...`
  /// elsewhere. Android will pass its own app-data path instead.
  factory SettingsStore.defaultLocation() {
    final String base;
    if (Platform.isWindows) {
      base = Platform.environment['APPDATA'] ?? Directory.systemTemp.path;
    } else {
      base = Platform.environment['XDG_CONFIG_HOME'] ??
          '${Platform.environment['HOME'] ?? Directory.systemTemp.path}/.config';
    }
    return SettingsStore(
      File('$base${Platform.pathSeparator}MediaPlayer${Platform.pathSeparator}settings.json'),
    );
  }

  final File file;

  Future<PlayerSettings> load() async {
    try {
      if (!await file.exists()) return const PlayerSettings();
      final json = jsonDecode(await file.readAsString());
      if (json is Map<String, Object?>) return PlayerSettings.fromJson(json);
    } on Object {
      // A damaged settings file must never stop playback; use defaults.
    }
    return const PlayerSettings();
  }

  Future<void> save(PlayerSettings settings) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(settings.toJson()),
    );
  }
}
