# Media Player MVP — Product Brief

Dec 9, 2026

## Summary and positioning

A free player for Android and Windows that plays local video and audio files on the first try, with the correct picture and sound. The promise is simple: **if it's a media file, it plays, and it plays right.**

The MVP wins on three things that existing players (VLC, MX Player, mpv, PotPlayer, foobar2000) each do only partly:

- **Plays everything:** a decoder for every common and niche format, with automatic fallback from hardware to software decoding.
- **Plays it right:** correct HDR and Dolby Vision colours, fully styled subtitles, and bit-perfect audio. Fans and audiophiles notice these details first.
- **Explains itself:** a one-tap panel shows exactly how the file is being decoded and output. When a file truly can't play, the app says why in plain words instead of showing a generic error.

Scope: Android and Windows, local files only, a pure player (no library or catalogue), free. Assumption: "fans" means movie, TV and anime enthusiasts who keep high-quality files.

## Target users

Three groups share one need: they collect high-quality files and notice right away when playback is wrong.

| User | Typical files | What goes wrong today | What wins them |
| --- | --- | --- | --- |
| Movie and TV fan | 4K HDR MKV, Dolby Vision, TrueHD/Atmos, DTS-HD | Purple and green Dolby Vision, washed-out HDR, no lossless surround on Android | Correct HDR and Dolby Vision, audio passthrough to a soundbar or receiver |
| Anime fan | MKV with 10-bit H.264 or HEVC, styled ASS subtitles, embedded fonts | Broken subtitle styling and fonts, 10-bit stutter on phones | Full subtitle rendering, efficient software decoding |
| Audiophile | FLAC, ALAC, DSD, APE, WavPack at 24-bit/96–192 kHz | System resampling, no DSD, gaps between tracks | Bit-perfect output, gapless playback, ReplayGain |

Jobs to be done:

1. "Open the file and it just plays."
2. "Be sure it's playing correctly": right colours, right audio format, no resampling.
3. "Adjust tracks and subtitles without digging through menus."

## Format support matrix

The MVP ships every **P0** format. **P1** joins if time allows, otherwise in v1.1. **Later** is post-MVP. Since the engine decodes with FFmpeg on both platforms, OS-level gaps (such as Windows needing a separate Store extension for HEVC) don't affect us.

Note on hev1: FFmpeg and Android's decoders play hev1-tagged HEVC without trouble. The hev1 problem is specific to Apple devices, so for this product it becomes a later "make compatible for iPhone" export feature (a relabel, no re-encode), not a playback fix.

### Video codecs

| Format | Why other players struggle | Tier |
| --- | --- | --- |
| H.264, including 10-bit (Hi10P) | No phone or GPU decodes 10-bit H.264 in hardware, so weak software decoders stutter | P0 |
| HEVC Main/Main 10 (hev1 and hvc1) | Windows needs a paid extension; some players reject 10-bit | P0 |
| AV1 | Devices older than about 2022 lack hardware decode; needs a fast software decoder (dav1d) | P0 |
| VP8, VP9 | Mostly fine; included for completeness | P0 |
| MPEG-2, MPEG-4 Part 2 (DivX/Xvid), VC-1/WMV | Dropped from many modern OS players | P0 |
| HEVC 4:2:2 and 4:4:4 (camera footage) | Hardware decode is rare | P1 |
| ProRes, DNxHD/DNxHR, CineForm | Editing formats, poorly supported outside editing apps | P1 |
| VVC / H.266 | Almost no player supports it; FFmpeg's decoder is still maturing | P1 |
| Legacy: RealVideo, Theora, Cinepak, MJPEG | Old files from archives and cameras | P1 |
| APV (Samsung pro codec) | Very new; decoder maturity to check | Later |

### HDR

| Format | Why other players struggle | Tier |
| --- | --- | --- |
| HDR10, HLG | Poor tone mapping makes the picture look washed out on SDR screens | P0 |
| Dolby Vision Profile 5 | Players without support show purple and green colours | P0 |
| Dolby Vision Profile 8 | Should fall back to the HDR10 layer; some players fail | P0 |
| HDR10+ | Dynamic metadata usually ignored | P1 |
| Dolby Vision Profile 7 (dual-layer, Blu-ray rips) | Full enhancement layer needs special handling | Later |

### Audio

| Format | Why other players struggle | Tier |
| --- | --- | --- |
| AAC, MP3, Opus, Vorbis, FLAC, ALAC, WAV, AIFF | Mostly fine; the bar is gapless and bit-perfect output | P0 |
| APE, WavPack, TTA | Often missing from mobile players | P0 |
| DSD (DSF, DFF) | Rarely supported; MVP converts it to high-resolution PCM | P0 |
| AC-3, E-AC-3 | Licensing made some Android players drop them | P0 |
| TrueHD, DTS, DTS-HD MA | Licensing; missing from many Android players | P0 (decode) |
| Passthrough of Atmos and DTS:X to a receiver | Needs exact output handling per device | P1 |
| Native DSD output (DoP) to a USB DAC | Device-specific | Later |
| AC-4, MPEG-H 3D Audio | No mature open-source decoder | Later |

### Containers

| Format | Why other players struggle | Tier |
| --- | --- | --- |
| MKV, WebM, MP4, MOV, M4A | MKV has no native support in many OS players | P0 |
| TS, M2TS, AVI, FLV, OGG, WMV/ASF | Broken indexes and timestamps in recordings and old files | P0 |
| MXF | Broadcast and pro cameras | P1 |
| Blu-ray (BDMV) and DVD (VIDEO_TS) folders and ISOs, unencrypted, no menus | Folder structure instead of a single file | P1 |
| Disc menus | Complex; low priority for a pure player | Later |

### Subtitles

| Format | Why other players struggle | Tier |
| --- | --- | --- |
| SRT, WebVTT, with auto-detected text encoding | Wrong encoding shows garbled characters | P0 |
| ASS/SSA with styling, effects and embedded fonts | Most players strip styling or ignore fonts | P0 |
| PGS (Blu-ray), VobSub (DVD) | Image-based; often unsupported on mobile | P0 |
| TTML, MicroDVD, SubViewer | Less common | P1 |

### Other

| Format | Tier |
| --- | --- |
| Damaged or partly downloaded files: play what can be decoded, skip the rest | P0 |
| Variable frame rate, high frame rate (120 fps), 8K | P0 (8K on capable devices) |
| Interlaced video with automatic deinterlacing | P0 |
| Spatial video (MV-HEVC): play one eye's view | P1 |
| 360°/VR video | Later |

## MVP scope

The MVP is a fast, correct player with expert detail one tap away. It has no library, network or conversion features.

### In

- **Opening files:** "Open with" from file managers and Explorer, a system file picker, folder browsing, recent files with resume position.
- **Playback engine:** hardware decoding first, automatic fallback to software, every P0 format.
- **Damaged files:** play past broken sections, rebuild missing seek indexes, fix wrong aspect ratios.
- **Tracks:** switch audio, subtitle and video tracks; auto-load an external subtitle with the same file name.
- **Subtitles:** size, position, delay, and encoding override; full styled rendering by default.
- **HDR:** tone mapping for SDR screens, Dolby Vision Profiles 5 and 8, native HDR output on HDR screens.
- **Audio quality:** passthrough toggle; bit-perfect mode (WASAPI exclusive on Windows, USB DAC on Android 14+); gapless; ReplayGain.
- **Audio files:** a simple Now Playing screen, folder-based queue, background playback, lock-screen and media-key controls.
- **Controls:** gestures on Android (seek, volume, brightness, double-tap skip); keyboard shortcuts on Windows; speed, screenshot, A-B loop.
- **Playback info panel:** codec, decoder (hardware or software), HDR format, audio output path and sample rate, dropped frames.
- **"Can't play" screen:** plain-language reason, file details, and a way to share a diagnostic report.

### Out (for now)

- Media library, posters, metadata
- Network sources (SMB, DLNA, Plex, Jellyfin), streaming, casting
- Conversion, export, editing
- Equalizer and DSP effects (candidate for v1.1)
- Dolby Vision Profile 7, disc menus, 360° video
- iOS, macOS, Android TV, Linux

## Core flows and key screens

Design principles: the first frame comes before any onboarding; the defaults are correct for most files; expert detail sits one tap away; the app always reports its true status.

### Flow 1: first open

1. The user taps a file in a file manager or Explorer and picks the app.
2. Playback starts immediately, with no onboarding or permission wall. On Android, folder access is requested only when the user first browses folders.
3. Controls fade out after 3 seconds. A single hint shows gestures or shortcuts once.

### Flow 2: a difficult file

1. The app probes the file and picks a decoder. If hardware decoding fails, it switches to software without interrupting playback.
2. If the file is damaged, playback continues past broken sections and a small note says "Skipped a damaged section."
3. If nothing can decode the file, the "Can't play" screen names the format, the reason, and a next step. One button shares a diagnostic report.

### Flow 3: tracks and subtitles

1. One button opens a sheet with Audio, Subtitles and Video tabs.
2. Each track shows language, format and channels in plain words, such as "English · Dolby TrueHD · 7.1".
3. Subtitle size, position and delay adjust live while the video keeps playing.

### Flow 4: audiophile check

1. In Settings › Audio, the user turns on bit-perfect mode.
2. The Now Playing screen shows a signal path badge, such as "FLAC 24/192 → USB DAC · bit-perfect".
3. If the system resamples, the badge turns amber and says why.

### Key screens

| Screen | Purpose |
| --- | --- |
| Home | Recent files with progress, folder browser |
| Video player | Full-screen playback, gestures, minimal controls |
| Tracks sheet | Audio, subtitle and video track selection and subtitle adjustments |
| Playback info panel | Codec, decoder, HDR format, audio output path, dropped frames |
| Now Playing (audio) | Artwork, queue, signal path badge, gapless and ReplayGain status |
| Can't play | Plain-language reason, file details, share report |
| Settings | Video, Audio, Subtitles, Advanced (decoder choice, debug log) |

## Technical architecture

Recommendation: build on **libmpv** (the engine behind mpv), with one shared UI codebase in **Flutter** using the media_kit package, which wraps libmpv on both Android and Windows. libmpv already includes most of this product's hardest work: FFmpeg decoding, libplacebo for HDR tone mapping and Dolby Vision colour, and libass for styled subtitles.

| Layer | Android | Windows | Built with |
| --- | --- | --- | --- |
| UI | Flutter | Flutter | media_kit (Dart) |
| Playback core | libmpv | libmpv | Custom build: FFmpeg, dav1d, libplacebo, libass |
| Hardware decoding | MediaCodec | D3D11VA | Through libmpv |
| Software decoding | FFmpeg, dav1d (AV1) | FFmpeg, dav1d (AV1) | Fallback when hardware fails |
| Video output | OpenGL ES or Vulkan | Direct3D 11 or Vulkan | libplacebo |
| Audio output | AAudio; bit-perfect USB mixer API on Android 14+ | WASAPI shared and exclusive; HDMI/S/PDIF passthrough | Native platform code where libmpv falls short |
| File access | Storage Access Framework, "Open with" intents | File associations, "Open with" | Native platform code |

Alternative: fully native apps (Kotlin + libmpv on Android, C++/WinUI + libmpv on Windows). This gives the most control over audio and battery use, but means two UI codebases. Choose it only if the team already has strong native developers on both platforms.

Build a **test library of about 200 sample files** before the first sprint. It should cover every row of the format matrix plus known damaged files. Every release must pass it. For a product that promises "plays everything", this library is the most important engineering asset.

## Licensing and legal risks

For a free app, the biggest risk is codec patents and trademarks, not engineering. Get a one-hour review with a media IP lawyer before launch; this brief is not legal advice.

| Risk | Why it matters | Mitigation |
| --- | --- | --- |
| Dolby and DTS audio patents (E-AC-3, TrueHD, DTS-HD) | Software decoders in a distributed app may need licences; some Android players have dropped these formats for this reason | Passthrough (no decoding) is lower risk; get legal advice on software decoding; keep decoders in a separately loadable module |
| HEVC patent pools | A software HEVC decoder may need a licence | Prefer the device's hardware decoder (already licensed by the maker); software fallback as a legal review item |
| Dolby Vision trademark | Logos and "certified" claims need a Dolby licence | Describe it factually in the playback info panel; no logos or certification claims |
| Open-source licences (FFmpeg, libmpv) | GPL requires releasing the app's source; LGPL allows a closed app if the libraries are linked dynamically | Decide early: open-source app (GPL build) or closed app (LGPL build) |
| Copy-protected discs | Bypassing AACS or CSS encryption is illegal in many countries | Support unencrypted folders and ISOs only |
| Royalty-free formats (AV1, VP9, Opus, FLAC, Vorbis) | No licensing cost | None needed |

## Success metrics

The MVP succeeds if files play on the first try and play correctly. The targets below are proposed starting points, to be adjusted after beta.

| Metric | Proposed target | How it's measured |
| --- | --- | --- |
| First-try play rate | 99% of opened files | Opt-in anonymous telemetry: format and result only, never file names |
| Test library pass rate | 100% of P0 files | Automated run on every release |
| Time to first frame (local 4K file) | Under 0.5 s on a mid-range device | Test library run |
| Crash-free sessions | 99.5% or higher | Play Console, Windows crash reporting |
| Battery use, 1080p HEVC (hardware decode) | Within 10% of the system player | Manual benchmark on 3 reference phones |
| Store rating | 4.5 or higher | Play Store, Microsoft Store |
| 30-day retention | 40% | Opt-in telemetry |

## Roadmap and open questions

| Phase | Adds |
| --- | --- |
| MVP | Android and Windows, local files, all P0 formats, playback info panel, bit-perfect audio |
| v1.1 | P1 formats, equalizer, Blu-ray and DVD folders, Atmos and DTS:X passthrough, "make compatible for iPhone" export |
| v2 | Network sources (SMB, DLNA, Jellyfin), a light library, Android TV |
| v3 | iOS and macOS, where Apple's licensing and App Store rules need their own review |

### Open questions

- [ ] Team size and target launch date?
- [ ] Open-source app (GPL) or closed app (LGPL build)?
- [ ] Minimum versions: Android 8 or later? Windows 10 or only Windows 11?
- [ ] Telemetry: opt-in anonymous, or none at all?
- [ ] Which fan group comes first, movie/HDR fans or anime fans? This sets the order of design polish.
- [ ] Long-term funding for a free app: donations, an optional supporter tier, or none?
- [ ] Product name and brand direction?
