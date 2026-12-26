# TRAPORA status

Last updated: 2026-12-26

**Current state:** endless scrolling levels with laps, tricks, creatures, food and points, in eight worlds with music that follows
the play. An animated title and a settings screen exist. Everything runs on the desktop and on Android 16 in an emulator.
**This version has not run on a phone, and nobody has heard its music and sounds.** The owner tried the version before
it on a phone: movement, look and smoothness were approved.

**Direction:** the owner replaced the single-screen levels of the specification. See `docs/GAMEPLAY_DESIGN.md`.

## Phases

| Phase | State | Still open |
|---|---|---|
| 0 Foundation | Done | - |
| 1 Core gameplay | Done | - |
| 2 Visual slice | Done, approved by the owner; graphics since improved | - |
| 3 Traps | 19 kinds of pieces: 5 creatures, 7 traps and tricks, 2 doors, food, gifts, platforms | More ideas, such as gravity reversal or wind |
| 4 Level design | 34 passages | Nobody has judged difficulty and fun of this version |
| 5 Generation | Working | - |
| 6 Surprise Director | Started: no trick returns before all others were played | Reacting to how the player plays |
| 7 Validation | Route finder checks every lap | Reaction times are not checked |
| 8 Worlds | 8 of 8 | - |
| 9 Progression | Saving, points, stars, settings | Statistics, achievements, level selection |
| 10 Performance | Draw calls low; slow devices drop the light effects by themselves | Measuring on phones |
| 11 Release | GitHub tests every change and publishes `main` as an APK | Google Play: account, AAB, store material |

## Working, and how it was checked

| Feature | Checked by |
|---|---|
| Movement rules, unchanged since approval | Unit tests |
| Every generated level can be finished, without any food | Route finder on every lap; 166 fresh levels surveyed on 2026-12-23, none invalid, none replaced |
| Levels 1 to 8 of one seed, one per world, from start to exit in the real game | Replay of the found route, with pictures |
| Every piece: rules, reset, copying | A rule test each |
| Every piece can be drawn in every moment | Integration test |
| Shield, star, second jump; points, series of stomps, stars | Unit and integration tests |
| Laps, return to the last lap, restart, result | Integration tests |
| Saving, continuing, damaged files, saves from the last version | Unit and integration tests; also on Android |
| Eight worlds with a song each, in three layers | Completeness tests and pictures. **Not heard by anyone.** |
| Music follows laps, series, star and death | Unit tests of the mix. **Not heard by anyone.** |
| Settings apply at once and are saved; starting over asks first | Integration tests; the screen opened and closed on Android |
| Title: Pip runs by itself, never dies, starts again at the end | Test over three seeds, and pictures |
| Touch controls, pause, back gesture, transitions | Integration tests |

### On Android 16 (emulator, x86-64 build, with a camera cutout)

Checked with screenshots: start picture and title fill the whole screen including the cutout, controls keep clear of it; a
fresh install; a save from the version before (level kept, lap restarted, because the levels changed); playing, dying,
pausing, settings, saving when leaving, continuing after the app was stopped. The emulator is slow, so the game turned its
light effects off there, as intended. The log shows no script errors. One Vulkan message appears when the app is left.

Not checked there: steering and jumping at the same time, finishing a level, vibration, sound, frame rate.

### Phone APK

`build/trapora-debug.apk` (arm64 and armv7, 67.3 MB, minimum Android 7, only the vibration permission) was built from this version
on 2026-12-26. It has not been installed on a phone.

## Test results

2026-12-26, `tools/run_tests.ps1`: project check passed, 158 tests in 20 files, all passing, in about 25 s.

## Known issues

- A normal player should need 3 to 5 minutes per level. That is an estimate from perfect runs of 75 to 132 s.
- Creating a level takes 1.4 s on average on the PC, 2.3 s at worst. The time on a phone is unknown. It happens in the
  background; the player sees "Growing a new level..." only if it is not ready.
- Enlarging the touch buttons beyond the default can make them cover the lowest part of the play area.
- Godot prints a leak warning when the process closes while music plays. Nothing accumulates during play.
- OpenGL has no 2D edge smoothing, so edges look slightly rougher on phones without Vulkan.

## Performance

On the development PC at 2400 x 1080, level 6: 1.6 ms per frame on average, 99% under 3.3 ms, longest 5.3 ms. At most 202 draw
calls per frame in levels 1 to 8. Not measured on a phone.

## Technical debt

- Text is written directly in scenes and scripts. It needs translation keys before the language setting.
- Not written yet: SYSTEM_DESIGN, LEVEL_VALIDATION (covered in PROCEDURAL_GENERATION) and PERFORMANCE.

## Decisions

| Decision | Reason |
|---|---|
| Long scrolling levels with laps instead of single screens | Owner, 2026-12-23 |
| 3 to 5 minutes per level, surprises, worlds, creatures, food, points, changing music, full screen | Owner, 2026-12-23 |
| All characters, worlds, songs and tricks are original | Other games inspire, but nothing is copied |
| Food only helps; no level needs it | Every level stays provably finishable |
| Every piece pays points once per level | Dying on purpose cannot raise the score |
| The game runs on its own simulation, not on Godot physics | What was proven possible is possible in play; long levels stay cheap |
| Time and deaths continue across laps | A lap is a safe point, not a new attempt |
| Godot 4.8-stable, GUT 9.7.1 | Latest stable at the start |
| Package name `com.trapora.game`, Android SDK licence accepted | Owner, 2026-12-23 |
| Art and audio made by code in the project | Original, sharp at any size, small, no licences |
| No autoloads, event bus or service registry | Part 15 forbids global mutable state |

## Publishing

The repository is <https://github.com/KiranKK1111/trapora>. `docs/RELEASE_GUIDE.md` describes the pipeline. Its version rules and a
signed release build were tested on the PC. On 2026-12-26 the pipeline published version 0.1.0. The published file was downloaded
and checked: version, signing key, Android 7 or newer, phone processors, vibration as its only permission. It was not installed.

## Next

1. Owner plays this version on a phone: fun, difficulty, length, music and sounds, frame rate, waiting times.
2. Adjust to what was found.
3. Surprise Director, statistics and achievements.
