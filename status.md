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
would feel regular. It would have, so six changes and ever more kinds of tricks were agreed, to be built before 0.2.0. All of that is published as 0.2.0.
The owner played it and reported a still picture before the title, trees that look like cartoons, other unconvincing graphics, and an icon that could be prettier. Then the owner
asked that whatever kills the hero does it believably: the tree squeezes, the fish eats. Then came a complete redesign of look, movement, effects
and sound. On 2026-12-28 the owner had the giant creatures that hunt from behind removed, asked for a factory wheel with spikes, sharper
backdrops and more natural creatures. **All of that is published as 0.3.0** (commit `7765c2f`, 2026-12-28): the pipeline passed, and the
downloaded APK has version 0.3.0 (code 3000) and the same signing certificate as 0.1.0. It has not been installed on a phone.
The owner played 0.3.0 and named five things: turning like paper, a body lying over a gap, the whirl into other worlds, hazards that are hard to
find in levels that are too hard, and unreal dying; then swinging logs that did not always kill and hang too long. **All of that is published as
0.3.1** (commit `fdaaa41`, 2026-12-28): the pipeline passed, and the downloaded APK has version 0.3.1 (code 3001) and the same signing
certificate. It has not been installed on a phone.
The owner played 0.3.1 and named five more things: an unpleasant jump sound, a wheel that moved straight over gaps and steps, a water creature
that rose out of the ground, the game getting stuck with glitches while the hero moves, and a pause button in the corner. Four are changed and
**published as 0.3.2** (commit `993f15a`, 2026-12-28): the pipeline passed, and the downloaded APK has version 0.3.2 (code 3002) and the same
signing certificate. **The sticking could not be reproduced on the PC and is open**: the owner was asked whether the whole game freezes or
the hero is stuck, and where.
The owner then showed the wheel of 0.3.2 hanging over a pit, and asked why the game is not smooth on a 120 Hz screen. Chase levels with ground
a wheel can roll over, steady pictures on fast screens and a "Show speed" switch are **published as 0.3.3** (commit `fe08e97`, 2026-12-28):
the pipeline passed, and the downloaded APK has version 0.3.3 (code 3003) and the same signing certificate. **Whether it is smooth at
120 Hz is unknown**: the owner was asked for the numbers of "Show speed".

**Direction:** the owner replaced the single-screen levels of the specification. See `docs/GAMEPLAY_DESIGN.md`.

## The redesign of 2026-12-27

The owner saw the build above and rejected its look, animation, effects, sound and art direction, and asked for a complete professional redesign
in ten phases, with everything realistic. The audit, the direction and the plan are in `docs/REDESIGN.md`. **None of it is published. None of it has
run on a phone, and nobody has heard any of the sound.** Everything below was done on the development PC on 2026-12-27.

| Phase | What exists now | Checked by | Not done or not checked |
|---|---|---|---|
| 1 Audit | Findings in `docs/REDESIGN.md`, pictures of the build before in `docs/images/before` | - | - |
| 2 Direction | "The lantern": dim worlds with a mood each, one warm light that the hero carries, ember red for danger, gold for reward | Pictures of all 30 worlds and of 3 behind the rifts | The owner has not seen it yet |
| 3 Characters and environments | Light and grade in every shader of the game; heroes with the proportions of people and natural eyes; glowing thorns | Tests (`test_redesign`), pictures of 13 poses of 4 heroes, of every world, of 8 catches | The models of creatures and scenery are those of the build before, shown in the new light. Wings of two heroes are large for the new bodies |
| 4 Animation | A new animator in layers: weight shift, glance, lean, braking, push-off, top of a jump, landing, flinch, getting up, limp body. No scaling to show movement | Tests for landing, braking, flinching, getting up, limp; all 24 heroes drawn in every movement; feet do not slide | Seen as single pictures only, never as a film. No slopes or ledges exist, so no sliding or climbing |
| 5 Effects and light | The wisp with small lights for powers; particles lit by the lantern; dust for steps and braking; embers where thorns shoot up; half the particles on slow devices; no bursts at a defeat | Tests of the effect player, pictures | Many traps still announce themselves by sound and movement only |
| 6 Sound | Six channels, a limiter, ducking, muffling, placed sounds, ten loops of air, steps for four grounds, 17 sounds from recorded instruments, all 104 cues levelled by measurement | Tests (`test_sound_channels`): buses, channels, placing, air for every world, fading, muffling. Loudness measured | **Nobody has listened.** The 87 sounds of single traps are still synthesised. The songs are those of 0.2.0, mixed differently |
| 7 Camera, interface, transitions | Camera as a damped spring with swing, dip and a slow move closer; soft closing dark; light that returns after a new try; new theme, logo, title, display, pause, result, settings, hero screen | Tests for the camera; pictures of seven screens | Seen as single pictures only |
| 8 Levels | Every lap follows one of four hand-written arcs of tension, with rest and a reward after a peak. Generator version 8 | Tests for the arcs; 48 fresh levels surveyed: none invalid, one lap laid out again, routes of 84 to 215 s | Whether it feels better has to be judged by people |
| 9 Performance | Slow devices skip the edge light and half of the particles, besides glow, rays and front shapes | Frame times on the PC, see Performance | Not measured on a phone. The new light costs about a third more time per frame on the PC |
| 10 QA | 22 new tests; all tests pass; both Android builds | See Test results and Android below | A real phone; ears |
| Hunters, changed on 2026-12-28 | The owner had the oak, the fish and the serpent removed; only the wheel hunts, redesigned as the crushing wheel of a factory engine with steel teeth, three to four times the hero, on the ground it crosses; the camera shows wheel and hero | Tests for size, ground and camera; pictures of its catch in play on the PC | Android |
| Owner's notes on 0.3.0, 2026-12-28 | Turning without the paper spin; knocked-down bodies fall onto real ground or into the pit, no white flash; the way into another world is a broken hole, not a whirl; touchable things brighter in the dusk, lantern reach 540; difficulty curve flattened, generator version 9 | Three new tests for falling bodies; all tests; a picture of the hole on the PC | Turning, falling and the brighter hazards were **not looked at in motion**; whether levels now feel fair; Android |
| Owner's notes on 0.3.1, 2026-12-28 | Wheel rolls over gaps and steps (`DoomView.get_rest`); softer jump sound; moray with a den of rocks and a swaying body; pause button away from the corner; the hero's light at the drawn place of the hero; turning needs 0.05 s | Tests for the wheel's rest on gaps and steps; pictures of wheel and moray in play on the PC; frame times: no frame over 30 ms in 45 s of missions 2 and 3 on the PC, showing a new world takes 40 to 85 ms there | **"The game gets stuck at some places" could not be reproduced on the PC** and is not known to be fixed. The jump sound is unheard. The light on a 90 or 120 Hz screen is unseen. Android |
| Wheel over pits, 2026-12-28 | The owner showed the wheel of 0.3.2 hanging over a pit wider than itself. Chase levels (The Hollow Below, The Grinding Works, The Great Escape) are now laid out only with gaps of at most 3 cells and steps of at most 2 rows, without floating islands or low ceilings; belts count as ground; generator version 10 | A test builds 24 chase levels and checks every gap, step and platform; pictures of The Hollow Below on the PC | Android; the pit fallback (`SINK`) still exists for levels built by hand |
| Smoothness at 120 Hz, 2026-12-28 | The owner asked why the game stutters on a 120 Hz screen. Not measured on the phone, so the cause is assumed: the phone cannot always draw 120 pictures a second. `FramePacer` holds half the rate of the screen when the game stays under 88 % of it for two windows of 3 s; edge smoothing 2 samples on phones; a "Show speed" switch in the settings shows the numbers | Tests for the choice of the limit, the two windows, the line of numbers and the saved switch; the settings screen looked at | **Nothing of this is seen on a phone.** Short freezes when a world is loaded are untouched. The owner was asked to switch "Show speed" on and report the numbers |
| Beetle, 2026-12-28 | The owner showed the beetle turning like paper. It is mirrored at once now; every other creature already was (searched all piece views for a turn that passes through a narrow width) | All tests | Not looked at in motion; Android |
| Swinging logs, 2026-12-28 | The owner found that touching them did not always kill, and that they hang too long. Kill reach 34 to 44 px, as far as the spikes are drawn; vines of 5 cells instead of 6 | Two new tests (reach follows the picture; room below for most of the swing); the passage played by the route finder in the tests; pictures in play on the PC | Android; whether it now feels right |
| Creatures, 2026-12-28 | The owner found water creatures and some land creatures ugly. Shark, pike, moray, puffer fish and clam remodelled in parts (teeth, jaws, fins, skin); small fish with fine fin rays and natural eyes; softer plumage for the owl | All creature sheets looked at before and after; the flooded cave in play on the PC | Android. Not changed: jellyfish, toad, frog, ladybird, moth, biting plant, and the furry snow creature with the scarf, which is an invented animal |
| Sharp scenery, 2026-12-28 | 32 sheets of backdrop pictures were drawn 1.15 to 2 times larger than their pixels; rendered again at full size; finer glow and mist textures | Every backdrop of the 30 worlds measured by script before and after; four worlds looked at 1:1 on the PC | The backdrops of the other worlds behind rifts; a phone with more than 1080 lines still enlarges everything |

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
| Whatever catches the hero does it in its own way, from beginning to end, on land and in water; afterwards everything is as before | A test over all kinds of pieces, a session test, and pictures from the real game of 22 catches |
| The app opens on the title, out of the dark, without a still picture | Integration test, and a recording of the first three seconds on the PC |
| New sculpted creatures, traps, buildings and things on the ground | Pictures of all thirty worlds, the six behind the rifts, and the changed pieces |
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

**After the redesign,** checked with a film and screenshots on 2026-12-27: installing over the build before, the start (Android's icon screen, about 5 s
of dark at the first start, then the new title with the hero and the wisp), continuing a saved game in mission 3, the new display and buttons, the light
of the lantern on the ground, a crusher, a hidden treasure, falls into pits with the count of tries, and the pause. The logs show no script or shader errors.
Memory: 362 MB. Not checked there since the redesign: everything else, above all the catches, water, the rifts, the rulers, sound, and the frame rate.

2026-12-28, emulator build with only the wheel and the sharper scenery: installed over the build before; The Great Escape in mission 10 filmed: the
new wheel with steel teeth comes and follows, the hero falls into the sea twice and starts again, the palms and the ship are sharp. Memory: 348 MB.
The very first start right after the emulator had booted failed once (`_start_success`); three more starts were clean, with no errors in the log.
Not checked there: the wheel rolling over the hero, The Hollow Below, The Old Wood and The Sunken Deep without their hunters, the other 29 worlds.

Later on 2026-12-28, emulator build with the remodelled creatures (phone APK 171 MB, 326 tests passing): installed over the build before, a sea
level in mission 4 filmed: the hero reaches the water, and small fish, jellyfish and clams are shown in it. No errors in the log. Memory: 378 MB.
Not checked there: swimming among them, a shark, pike, moray or puffer fish up close, any catch in the water, the owl.

Evening of 2026-12-28, emulator build with the owner's five notes on 0.3.0 (329 tests passing, phone APK 171 MB): installed over the build
before, mission 1 filmed for 12 s: running, jumping, collecting, a growing wheel, no crash. Memory: 365 MB. The first start after the update
logged three messages about the header of cached shaders, because shaders changed; the second start logged none.
Not checked there: a turn to the left, a hero knocked down, the hole into another world, any death beside a pit.

Night of 2026-12-28, emulator build with the owner's notes on 0.3.1 (332 tests passing, phone APK 171 MB): installed over the build before,
The Great Escape in mission 10 filmed for 12 s: the wheel comes rolling on the ground, the pause button stands clear of the corner, no script
errors. Memory: 350 MB. Not checked there: the wheel over gaps and steps, the moray, the jump sound (the emulator was not listened to), and
whether the game still gets stuck anywhere: the emulator shows 60 pictures a second, so the trembling light could not show there either.

Late on 2026-12-28, emulator build with the rolling ground for the wheel, the frame pacing and the speed display (338 tests passing, phone
APK 171 MB): installed over the build before, mission 10 started from a saved game with "Show speed" on. The line reads "60 pictures/s,
longest wait 33 ms, screen 60 Hz, rich". No script errors. The emulator's screen has 60 Hz, so the pacing had nothing to do there, and
**nothing of it has been seen at 120 Hz**. An emulator started before had stopped answering while the PC was short of memory, and was stopped.

Before the redesign:

Checked with screenshots and a film on 2026-12-27 with this version: installing over the build before, continuing a saved game, and The Great Escape in
mission 10: the giant wheel stays on the hero, takes the powers one by one, rolls over the hero, and the next try starts. A build an hour before, without
the last change to the hunters, showed the start of the app (Android's own icon screen, dark for 2.5 to 3 s, then the title, no still picture), a forest
level, a sea with swimming, and 386 MB of memory. The saved games were prepared. The logs show no script errors. Checked with builds before, not repeated:
a fresh install, choosing a hero, pausing, settings, stopping the app, finishing a level, a storm, the dark mission, the ground opening, The Old Wood, Furnace Heart.

Later the same day: mission 1 up to its hole, the fall into The Old Wood, and the oak waking up, walking after the hero and squeezing.

Not checked there: **every catch except the wheel and the oak** (the fish and the others were only seen on the PC), the rulers, night, the other special missions, rewards, lakes with their new plants and fish, escaping from a rift, the other four rift worlds, the star rush, the
screen jokes, vibration, sound, frame rate.

### Phone APK

`build/trapora-debug.apk` (arm64 and armv7, 172 MB, minimum Android 7) was built on 2026-12-28, after the hunters were removed and the scenery sharpened. It has not
been installed on a phone. The recorded music makes it larger: about 90 MB of it are songs.

## Test results

2026-12-28, after the owner's notes on 0.3.0, `tools/run_tests.ps1`: project check passed, 338 tests in 45 files, all passing. On a computer short of memory, set `TRAPORA_TEST_PLACES` to run fewer files at once. Before the redesign there were 304, the version before had 298, and on 2026-12-26 also with only four pool threads. In an earlier run one
test process ended before it started, because Windows could not load a system library (0xc06d007f) while other programs were
starting. Forty repetitions of that file passed.

A test of the redesign found a bug before anybody could meet it: the arcs of the laps were read as empty lists, so every passage would have been built
at difficulty 0 and no trick would ever have been dealt. Pictures found two grounds, honeycomb and coloured blocks, that glowed in the dusk like lights.

Earlier, the new tests and pictures found two bugs before anybody could meet them: the shader for night and storm did not compile, which the project check now notices, and the rising
fire looked like water in some worlds.

A third bug showed in the emulator: when the game had judged the speed of the device, once in the first minutes, it let go of the held buttons. A test covers it now.

Two serious bugs of the build before were found in the emulator, not by the tests that existed then. Both have regression tests now:

- Level creation and loading waited for each other in Godot's thread pool. On four cores, falling into another world froze the game.
- Whoever pressed jump in the wrong rhythm never got out of the water.

## Known issues

- Android shows its own white screen with the app icon for a moment before the game starts. Making it dark needs a custom Gradle build.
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
With water and the new scenery, at 2400×1080: level 4 (a sea) 1.4 ms on average, 99% under 2.8 ms, longest 38.6 ms once at the start; level 14 1.9 ms on average, 99% under 3.1 ms, longest 7.4 ms. Part of that is the desktop pacing the window. Version 0.2.0, at 2400×1080 without vertical sync, levels 4, 5, 31 and 35: 1.6 to 3.2 ms on average. The graphics chip needs 2 ms for most
frames and, in runs of any level, sometimes 8 to 12 ms, because the laptop changes its clock speed. 99% stayed under 12 ms, the longest frame took 18.6 ms. Printing during a measurement
causes hiccups of 17 to 20 ms of its own, so collect values and print at the end. At most 227 draw calls per frame.
With the new pictures and catches: level 4 1.5 ms on average, 99% under 2.8 ms, longest 5.8 ms; level 14 about 2 ms, 99% under 3 ms, longest 7.5 ms, and 36 ms in one of three runs.

After the redesign, at 2400×1080 without vertical sync: level 4 1.9 ms on average, 99% under 3.0 ms, longest 18.1 ms; level 14 2.7 ms on average, 99% under 4.4 ms, longest 40.9 ms once.
That is about a third more than before, for the light of the lantern, the grade and the edge light, and still a sixth of what 60 frames per second allow on this PC.

## Technical debt

- Text is written directly in scenes and scripts. It needs translation keys before the language setting.
- Not written yet: SYSTEM_DESIGN, LEVEL_VALIDATION (covered in PROCEDURAL_GENERATION) and PERFORMANCE.

## Decisions

| Decision | Reason |
|---|---|
| Long scrolling levels with laps instead of single screens | Owner, 2026-12-23 |
| 3 to 5 minutes per level, surprises, worlds, creatures, food, points, changing music, full screen | Owner, 2026-12-23 |
| All characters, worlds, songs and tricks are original | Other games inspire, but nothing is copied |
| A complete redesign: one identity, real bodies and deaths, light, mist, weight, a quiet interface, sound in channels | Owner, 2026-12-27; "the lantern" and all details are mine |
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

On 2026-12-27 the pipeline tested, built and published version 0.2.0. The published file was downloaded and checked: version, checksum and
the same signing key as 0.1.0, so it should install over it. That has not been tried.

## Next

1. Owner plays this version on a phone: swimming, the new scenery, tricks and jokes, the six other worlds, difficulty, powers, star rush, heroes, music, frame rate, waiting times.
2. Adjust to what was found.
3. Surprise Director reacting to how somebody plays, statistics and achievements.
