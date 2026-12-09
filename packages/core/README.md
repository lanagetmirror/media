# media_core

The part both apps share. Pure Dart (no Flutter), so it also runs in
command-line tools such as the headless media checker.

| File | What it does |
| --- | --- |
| `lib/src/engine.dart` | `PlaybackEngine`: wraps media_kit's `Player` (libmpv) with this product's defaults: hardware decoding first with software fallback, libass subtitles, auto-loaded external subtitles, damaged-file tolerance. |
| `lib/src/playback_info.dart` | `PlaybackInfo`: codec, hardware/software decoder, HDR format, audio output and sample rates, dropped frames. Read from libmpv properties. |
| `lib/src/probe.dart` | `MediaProbe`: container, duration and every track with its codec, language and channels, in plain words. |
| `lib/src/settings.dart` | `PlayerSettings` and `SettingsStore` (a small JSON file). |
| `lib/src/formats.dart` | The file extensions the apps offer to open. |

Run the tests: `cd packages/core` then `dart test`.
