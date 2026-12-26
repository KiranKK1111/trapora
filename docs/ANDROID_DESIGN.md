# Android design

## Build configuration

| Setting | Value | Reason |
|---|---|---|
| Package | `com.trapora.game` | Confirmed by the owner. Permanent after the first Play release. |
| Renderer | Mobile, falling back to OpenGL | Specification Part 3 |
| Debug build | Prebuilt template, APK | Fast to build and needs no Gradle project |
| Release build | Prebuilt template, APK, built on GitHub | See `RELEASE_GUIDE.md`. Google Play needs an AAB from Gradle, added in Phase 11. |
| Architectures | `arm64-v8a`, `armeabi-v7a` | Current and older phones. `x86_64` only for emulators. |
| Orientation | Sensor landscape | Works for either hand |
| Permissions | `VIBRATE` only | The game is offline and requests nothing else |
| Textures | ETC2/ASTC | Required for Android GPUs |

Debug builds use Godot's defaults: minimum SDK 24 (Android 7) and target SDK 36 (Android 16). Google Play raises its target requirement
every year, so the release value must be checked against current policy in Phase 11.

Signing keys and passwords never enter the repository. Release signing reads `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`,
`GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`.

## Setting up a build machine

1. Run `tools/setup_toolchain.ps1`. It downloads Godot, the export templates and the JDK, checks each checksum, and
   creates a debug signing key.
2. Run `tools/setup_android_sdk.ps1`. It installs the Android SDK packages. Google's
   [licence terms](https://developer.android.com/studio/terms) apply. The owner accepted them for this project on
   2026-12-23.
3. Run `tools/build_android.ps1`. It runs all checks, then writes `build/trapora-debug.apk`.

Everything stays inside `.toolchain/`.

To install the APK, enable USB debugging on the phone, connect it and run
`.toolchain/godot/editor_data/android-sdk/platform-tools/adb.exe install -r build/trapora-debug.apk`.

## Emulator

`tools/build_android.ps1 -Emulator` builds an x86-64 APK. The emulator and an Android 16 image are installed in the
SDK folder, with a virtual phone named `trapora_phone` in `.toolchain/avd`. Set `ANDROID_AVD_HOME` to that folder before
starting `emulator.exe`. The emulator uses the PC's graphics card, so its speed says nothing about phones.

## Behaviour on the device

- **Leaving the app** pauses the attempt and releases every touch, so a held button cannot stick. The game stays
  paused on return until the player resumes.
- **The back gesture** pauses a running attempt, and resumes a paused one. It never quits mid-level. On the title
  screen it leaves the game. Android 16 reports one press twice, so repeats within 250 ms are ignored.
- **Cutouts:** the background fills the whole screen and controls stay inside the safe area.
- **Screen shapes:** on a 20:9 phone the extra width beside the playfield holds the touch controls. On a 4:3 tablet
  the extra height sits above and below it.
- **Refresh rate:** rules run at 60 steps per second and rendering interpolates to the display rate.

## What needs a physical device

Touch latency, thumb comfort, haptics, thermal behaviour, frame pacing, memory and battery. A desktop window can
check layout and logic only.
