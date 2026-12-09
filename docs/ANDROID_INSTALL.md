# Installing the Android test build

The app isn't on the Play Store yet, so you install the APK file directly
("sideloading"). This takes about two minutes.

## 1. Pick the right file

| File | Use it for |
| --- | --- |
| `MediaPlayer-arm64.apk` | Almost every phone from 2017 onwards. **Start with this one.** |
| `MediaPlayer-arm32-older-phones.apk` | Only if the first one says "App not installed" on an older or budget phone. |

## 2. Get the file onto your phone

The easiest way: on your phone, open
<https://github.com/lanagetmirror/media/releases/tag/android-latest> in the
browser, sign in to GitHub, and tap the APK under **Assets**. It goes into
your Downloads.

Or:

- **From your computer:** connect the phone with a USB cable, choose "File
  transfer" on the phone, and copy the APK into the phone's `Download`
  folder.
- **By cloud or email:** put the APK in Google Drive (or email it to
  yourself) and download it on the phone.

## 3. Install it

1. On the phone, open the **Files** app (or **My Files** on Samsung), go to
   **Downloads**, and tap the APK.
2. Android will say it can't install apps from this source. Tap
   **Settings**, switch on **Allow from this source**, then go back.
3. Tap **Install**. If Play Protect warns about an unknown app, tap
   **More details → Install anyway**. (It warns because the app isn't from
   the Play Store; that's expected for a test build.)
4. Tap **Open**.

## 4. Check that it works

Use a few files you already have on the phone, ideally a mix of: a phone
camera video, a downloaded MKV film or anime episode, and a music file
(FLAC or MP3).

| Check | What you should see |
| --- | --- |
| Open from the app | Tap **Open a file**, pick a video. It starts playing straight away. |
| Open with | In the Files app, tap a video, choose **Media Player**. It plays. |
| Controls | Tap the screen to show or hide controls; they fade after 3 seconds. |
| Seek | Double-tap the left or right third to jump 10 seconds; swipe sideways to scrub. |
| Volume and brightness | Swipe up or down on the right side (volume) or left side (brightness). |
| Subtitles | An MKV with styled anime subtitles keeps its fonts, colours and positions. |
| Playback info | Tap the **ⓘ** button. You see the codec, **Hardware (mediacodec)** or **Software**, the HDR format, audio codec, sample rate and dropped frames. |
| Software fallback | In the info sheet, switch on **Force software decoding**. Playback continues; the Decoder line changes to **Software**. |
| Audio file | A FLAC or MP3 plays with a music-note screen. |

If something doesn't play or looks wrong, open the info sheet, take a
screenshot, and send it along with the file name and your phone model.

## Known limits of this first build

- No subtitle or audio track picker yet (the default tracks play).
- No recent files or resume position yet.
- Music stops when you leave the app (no background playback yet).
- HDR videos are tone-mapped to a normal (SDR) picture, even on HDR
  screens.
