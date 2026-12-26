# TRAPORA status

Last updated: 2026-12-27

**Current state:** endless scrolling levels with laps in thirty worlds, six more worlds that suddenly swallow the hero, real water to swim in,
natural scenery from pictures of 3D models, twenty heroes and four secret ones,
five powers and a sixth to win, a star rush in every level, tricks that never stop coming and change after a defeat, special missions, four rulers to beat, jokes the game plays with its own picture, and music recorded
with real instrument sounds. The next level follows by itself. Everything runs on
the desktop and on Android 16 in an emulator. **This version has not run on a phone, and nobody has heard its music and new sounds.**
The owner played version 0.1.0 on a phone and approved length and movement. After the next build, the owner asked for professional and
elegant music, 20 more beautiful heroes, and funnier, less expected tricks. Then the owner asked for levels that follow by themselves, growing
wheels, springs, hidden treasures, place swaps, a way back in time, and sudden other worlds. Last, the owner asked for realistic water, fish and plants, real swimming,
more realism everywhere, more sudden changes of world, and a world full of trees with unexpected traps. Then the owner asked whether level 100
would feel regular. It would have, so six changes and ever more kinds of tricks were agreed, to be built before 0.2.0 is published. All of that is built; the owner has not judged it yet.

**Direction:** the owner replaced the single-screen levels of the specification. See `docs/GAMEPLAY_DESIGN.md`.

## Phases

| Phase | State | Still open |
|---|---|---|
| 0 Foundation | Done | - |
| 1 Core gameplay | Done | - |
| 2 Visual slice | Done, approved by the owner; graphics since improved | - |
| 3 Traps | 57 kinds of pieces; many tricks have two versions, and all grow up and mix | Whether they surprise enough now |
| 4 Level design | 84 passages, 60 of them tricks, one more trick for each world, 8 kinds of sections under water; 8 endings; 7 kinds of special missions; 4 rulers; 6 worlds behind rifts | Nobody has judged difficulty and fun of this version |
| 5 Generation | Working | - |
| 6 Surprise Director | Started: `TrickBook` spreads tricks out over hundreds of levels, remembers them, and lets them rest | Reacting to how the player plays |
| 7 Validation | Route finder checks every lap | Reaction times are not checked |
| 8 Worlds | 30, the owner asked for 25 to 30, and 6 behind the rifts; 3 are seas, 13 have lakes | - |
| 9 Progression | Saving, points, stars, powers, heroes, rewards at great missions, settings | Statistics, achievements. No level selection: the owner does not want one. |
| 10 Performance | Optimised and measured on the PC; slow devices drop the light effects by themselves | Measuring on phones |
| 11 Release | GitHub tests every change and publishes `main` as an APK | Google Play: account, AAB, store material |

## Working, and how it was checked

| Feature | Checked by |
|---|---|
| Movement rules, unchanged since approval | Unit tests |
| Every generated level can be finished, without any food | Route finder on every lap, before and after a defeat; 64 fresh levels up to number 501 surveyed on 2026-12-26, none invalid, one lap replaced |
| Several levels of one seed in the real game, last among them 1, 3, 5, 7 and 8 | Replay of the found route, with pictures |
| New kinds of tricks in every set of five levels up to 300, something new in every level up to 120, no trick back within two levels | Tests over three players |
| Every written, grown and world trick, 30 mixtures | Route finder at three difficulties, before and after a defeat, and a star rush, in every test run. All 280 plain and 280 grown mixtures once. |
| Special missions | A test for each kind; pictures of six kinds from the real game |
| Rulers: each can be beaten without any power, even at the highest speed, and none can be waited out | A scripted fighter; three of them also beaten in the real game, with pictures |
| Ruler behind the exit: call, defeat, only the fight again, victory, next level | Session test |
| Night and storm, with their dangers | Tests, and pictures from the real game |
| Doors, belts, ice, shadow, balloons, quicksand, cakes, pianos, statues, ghosts, lightning, unseen bridges | A rule test each, and pictures of nearly all from the real game |
| All thirty world tricks | Pictures of each in its world |
| Rewards: heroes, Phoenix, treasure; won once, kept after starting over | Integration tests, and pictures |
| Wheels, springs, treasures, magician, alarm clock | Rule tests, session tests, and pictures from the real game |
| Swimming: diving, strokes, sinking, walking on the bottom, leaping out; running and jumping on land unchanged | Rule tests, session test, and pictures from the real game |
| Sharks, pikes, puffer fish, eels, jellyfish, clams, falling trees, swinging logs | Rule tests, and pictures from the real game |
| Seas and lakes in the real game, each with its own plants and fish | One lake level (8) played to its end, levels 4, 5, 12 and 14 played in part or whole, with pictures |
| Natural scenery in all thirty worlds and the six behind the rifts | Pictures of every world, looked at one by one |
| Worlds behind the rifts: five proven by the route finder, the Grump beaten by a scripted fighter | Tests, and each of the six played to its end in the real game with pictures |
| Rift in, defeat inside, escape, return to the same place; back one lap; treasure pays once | Integration tests |
| The next level follows by itself; a touch makes it sooner; no buttons to choose | Integration test; without touch also on Android |
| Every level has exactly one star | Test, and the survey |
| Every piece: rules, reset, copying | A rule test each |
| Kicks, sneezes, peels, giants, clouds, signs | Rule tests, and pictures from the real game |
| Screen jokes, remarks, tumbling; buttons stay as they are | Integration tests, and pictures with both renderers |
| Every piece can be drawn in every moment | Integration test |
| Five powers, star rush; points, series of stomps, stars | Unit and integration tests, and pictures |
| Twenty-four heroes: drawn in every movement, feet do not slide, choice is saved | Integration tests and pictures; choosing also on Android |
| Laps, return to the last lap, restart, result | Integration tests |
| Saving, continuing, damaged files, saves from the last version | Unit and integration tests; also on Android |
| Thirty worlds and six behind the rifts, with a song each, in three layers | Completeness tests, and pictures of every world. **The new recordings have not been heard by anyone.** |
| Only two worlds stay in memory | Integration tests, and measured |
| Music follows laps, series, star and death | Unit tests of the mix |
| Settings apply at once and are saved; starting over asks first | Integration tests; the screen opened and closed on Android |
| Title: the hero runs by itself, never dies, starts again at the end | Test over three seeds, and pictures |
| Touch controls, pause, back gesture, transitions | Integration tests |

### On Android 16 (emulator, x86-64 build, with a camera cutout)

Checked with screenshots on 2026-12-27 with this version: installing over the build before, continuing a saved game, running and jumping at the same time (touch
and key), a storm in Lanternwood with a shadow at the heels, the last lap of mission 25, losing powers and tries, and a button that stays held while the game switches to plain
graphics. The build an hour before showed the dark mission and The Great Escape with its giant wheel. The saved games were prepared. The logs show no script errors. Checked with builds before, not repeated: a fresh install, choosing a hero,
pausing, settings, stopping the app, finishing a level, seas and swimming, the ground opening, The Old Wood, Furnace Heart.

Not checked there: **the rulers**, night, the other special missions, rewards, lakes with their new plants and fish, escaping from a rift, the other four rift worlds, the star rush, the
screen jokes, vibration, sound, frame rate.

### Phone APK

`build/trapora-debug.apk` (arm64 and armv7, 157 MB, minimum Android 7) was built from this version on 2026-12-27. It has not
been installed on a phone. The recorded music makes it larger: about 90 MB of it are songs.

## Test results

2026-12-27, `tools/run_tests.ps1`: project check passed, 298 tests in 41 files, all passing, and on 2026-12-26 also with only four pool threads. In an earlier run one
test process ended before it started, because Windows could not load a system library (0xc06d007f) while other programs were
starting. Forty repetitions of that file passed.

The new tests and pictures found two bugs before anybody could meet them: the shader for night and storm did not compile, which the project check now notices, and the rising
fire looked like water in some worlds.

A third bug showed in the emulator: when the game had judged the speed of the device, once in the first minutes, it let go of the held buttons. A test covers it now.

Two serious bugs of the build before were found in the emulator, not by the tests that existed then. Both have regression tests now:

- Level creation and loading waited for each other in Godot's thread pool. On four cores, falling into another world froze the game.
- Whoever pressed jump in the wrong rhythm never got out of the water.

## Known issues

- When the app was started within a second after the emulator's own start-up, Android closed its window at once and the app ended.
  Four starts after that worked. Nothing of the game was running yet.
- A normal player should need 3 to 5 minutes per level. The owner found the length of 0.1.0 right. Perfect
  runs now take 121 to 256 s in ordinary levels, with the visits to other worlds, so a normal player may need longer than 5 minutes.
- Creating a level alone takes 0.2 to 2.5 s on the PC, about a third of the time before. The time on a phone is unknown. It happens in the
  background; the player sees "Growing a new level..." only if it is not ready.
- Each ruler is the same fight every time, only faster later. Whether they are fun or too hard has to be found out by people.
- At about level 570 a player knows all 680 kinds of tricks. After that only their order, the levels and the places are new.
- Enlarging the touch buttons beyond the default can make them cover the lowest part of the play area.
- If Android ends the app without telling it, points and defeats since the last lap are lost. Leaving it normally saves them.
- Godot prints a leak warning when the process closes while music plays. Nothing accumulates during play.
- OpenGL has no 2D edge smoothing, so edges look slightly rougher on phones without Vulkan.

## Performance

On the development PC. Not measured on a phone.

| | 0.1.0 | Build before the water |
|---|---|---|
| Creating a level (levels 1, 7, 22) | 1.8, 2.6, 2.4 s | 0.9, 1.4, 1.3 s |
| One simulation step | 30 to 34 us | 12 to 13 us |
| Drawing at the start of a level | about 65 ms | about 20 ms |
| Memory of the game | 166 MB with all worlds loaded | 118 to 128 MB, however many worlds there are |

Three runs of 30 s through levels 7 and 11, about 45,000 frames: 1.8 to 2.3 ms on average, 99% under 9.6 ms, longest 14.2 ms, so no
frame misses the 16.7 ms of 60 frames per second. After the new tricks, levels 3, 6 and 8: 1.3 ms on average, 99% under 3.3 ms, longest 16.6 ms. Behind the rifts: 1.1 to 1.4 ms on average, 99% under 2.7 ms, longest 17.9 ms once.
With water and the new scenery, at 2400×1080: level 4 (a sea) 1.4 ms on average, 99% under 2.8 ms, longest 38.6 ms once at the start; level 14 1.9 ms on average, 99% under 3.1 ms, longest 7.4 ms. Part of that is the desktop pacing the window. With this version, at 2400×1080 without vertical sync, levels 4, 5, 31 and 35: 1.6 to 3.2 ms on average. The graphics chip needs 2 ms for most
frames and, in runs of any level, sometimes 8 to 12 ms, because the laptop changes its clock speed. 99% stayed under 12 ms, the longest frame took 18.6 ms. Printing during a measurement
causes hiccups of 17 to 20 ms of its own, so collect values and print at the end. At most 227 draw calls per frame.

## Technical debt

- Text is written directly in scenes and scripts. It needs translation keys before the language setting.
- Not written yet: SYSTEM_DESIGN, LEVEL_VALIDATION (covered in PROCEDURAL_GENERATION) and PERFORMANCE.

## Decisions

| Decision | Reason |
|---|---|
| Long scrolling levels with laps instead of single screens | Owner, 2026-12-23 |
| 3 to 5 minutes per level, surprises, worlds, creatures, food, points, changing music, full screen | Owner, 2026-12-23 |
| All characters, worlds, songs and tricks are original | Other games inspire, but nothing is copied |
| Levels follow by themselves, no level selection; wheels, springs, treasures, swaps, back a lap, sudden other worlds; hard, with unlimited tries | Owner, 2026-12-26; the details are mine |
| Swimming, natural scenery, rifts from level 1 on and two in later levels, The Old Wood and The Sunken Deep | Owner, 2026-12-26; the details are mine |
| No air to run out of | Swimming should be free and beautiful; there is enough danger in the water |
| Scenery is modelled in 3D and saved as pictures | Looks natural, but costs a phone no more than drawing |
| Tries are counted from the first defeat in a level and never limited | A fight for life, without punishment |
| Tricks that keep growing in number, grow up, mix and rest; special missions; world tricks; night and storm; rulers and rewards | Owner, 2026-12-26; the details are mine |
| 20 heroes, professional music, funnier tricks | Owner, 2026-12-26; the details are mine |
| 30 worlds, 5 powers, star rush of 12 s, tricks that change after a defeat | Owner's feedback on 0.1.0, 2026-12-26; the details are mine |
| Heroes differ only in looks | No choice may be a disadvantage |
| Food only helps; no level needs it | Every level stays provably finishable |
| Every piece pays points once per level | Dying on purpose cannot raise the score |
| The game runs on its own simulation, not on Godot physics | What was proven possible is possible in play; long levels stay cheap |
| Time and deaths continue across laps | A lap is a safe point, not a new attempt |
| Godot 4.8-stable, GUT 9.7.1 | Latest stable at the start |
| Package name `com.trapora.game`, Android SDK licence accepted | Owner, 2026-12-23 |
| Art and sounds made by code in the project | Original, sharp at any size, small, no licences |
| Own songs, played by the MuseScore_General instruments (MIT) | Synthesised instruments did not sound professional |
| Screen jokes only on calm ground, never on the buttons | Funny, but never unfair |
| No autoloads, event bus or service registry | Part 15 forbids global mutable state |

## Publishing

The repository is <https://github.com/KiranKK1111/trapora>. `docs/RELEASE_GUIDE.md` describes the pipeline. Its version rules and a
signed release build were tested on the PC. On 2026-12-26 the pipeline published version 0.1.0. The published file was downloaded
and checked: version, signing key, Android 7 or newer, phone processors, vibration as its only permission. It was not installed.

## Next

1. Owner plays this version on a phone: swimming, the new scenery, tricks and jokes, the six other worlds, difficulty, powers, star rush, heroes, music, frame rate, waiting times.
2. Adjust to what was found.
3. Surprise Director reacting to how somebody plays, statistics and achievements.
