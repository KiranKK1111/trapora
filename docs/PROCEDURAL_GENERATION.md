# Procedural generation

Status: the generator, its plan of tricks and its route check work. The Surprise Director is still a design.

## Reproducing a level

The run seed, `LevelGenerator.VERSION` and the level number decide everything. The order in which levels are created does
not matter. `SeededRandom` belongs to the project, uses integers only and is pinned by a test. Another test pins one
complete level: if it fails, the version has to be raised.

## Pipeline

1. The level number gives a difficulty from 0 to 100 and the number of laps. Difficulty rises slowly, `6 + 70 (n - 1) / (n + 14)` plus a rhythm
   of easier and harder levels: about 32 in mission 10, 60 in mission 50, never above 80. The owner found the steeper curve of 0.3.0 too hard.
2. A plan decides which lap holds the star (never the first or the last), in which laps the ground opens (one in level 1, two later), where the alarm clock waits, and which of the eight endings the level has. Endings
   take turns, so eight levels in a row end differently.
3. `LapBuilder` lays out a lap from left to right. The generator picks passages by weight, first level and kind.
   Tricks come from `TrickBook`, in the order of a `SurpriseDeck`. Each lap gets one power food, and each except that of the star a hidden
   treasure.
   In worlds with water, `SeaBuilder` adds stretches to swim: a shore, a dive, sections with one danger each, and a way out. In a sea most of a lap
   is water, in worlds with lakes some of it. The kind of water (`Water.DRY`, `LAKES`, `SEA`) belongs to the world and is part of the level code.
   Two laps show the trick of the world (`WorldTrickPassage`), at night and in a storm two more a danger of the weather.
   Every fifth level is laid out by the rules of `SpecialMission` instead; every 25th gets the arena of a ruler as its `finale`.
   Every lap follows a `LapArc`, one of four shapes written by hand: a slow climb, two peaks with a valley, a long calm before an ambush, or
   trouble from the first step. Along the arc the passages get between half and a little more than the difficulty of the level, tricks are dealt
   only where the arc is high, and after a peak the player finds open ground and something to collect. The last lap of a level always climbs to its end.
4. `LevelStructureValidator` checks the lap: bounds, overlaps, safe start.
5. `RouteFinder` plays each lap twice: once as a newcomer meets it, once with the tricks of
   somebody who has died in it. If one of them has no way through, the lap is laid out again from the next seed, up to 6 times.
   All laps are played in parallel, on four threads if the player is waiting and on two otherwise. The result does not depend on the threads.
6. After that, a simple lap of small gaps and calm ground is used. It is played too.
7. The accepted laps are joined.
8. For each place where the ground opens, `RiftBuilder` lays out the world behind it as a small level of its own. It is played twice as well, and laid
   out again, a little easier each time, up to 5 times. If nothing works, the ground stays closed. The arenas of the rulers are always the
   same and are proven by a test instead.

## The plan of tricks

`TrickBook` plans level after level, because each plan depends on what was played before. It depends on the run seed and the level number only, so a level can still be
created alone and in any order. Planning up to level 100 takes about 60 ms, up to level 999 about 2 s. After 1,000 levels the plan begins anew, with
everything known, because nobody can wait for the plan of a million levels.

`GrownPassage` and `DuoPassage` wrap a written trick, so every new one brings a grown version and up to ten mixtures. All 280 plain and 280 grown mixtures were
proven one by one. Those that failed are listed in `DuoPassage.REFUSED` and never dealt.

## The route finder

It searches with real moves (run, wait, jumps of three lengths, and in water swimming with and without strokes) in `LevelSimulation`, the same simulation the game runs
on. A level is therefore tested against what is actually played, not against an approximation. During the search the
player is 5% slower and jumps 5% lower, so that a passable lap leaves a little room. Food and the star do not exist there.

What it does not prove: that a lap is fun, or that its difficulty feels right. People have to judge that.

The likely moves, running and a full jump, are tried first at every place. The others follow only when the search gets stuck. That made it three times as fast
without losing a level.

## Measured on the development PC, 2026-12-27

48 levels of generator version 8, with the arcs, from fresh seeds, levels 1 to 60: none invalid, one lap laid out again, no simple laps needed. The proven routes take
84 to 215 s, 162 s on average. Creating a level alone takes 1.4 s on average and 3.5 s at most, with four of them at the same time.

## Measured on the development PC, 2026-12-26, before the arcs

64 levels of generator version 7 from a fresh seed, 1 to 56 and eight more up to 501: none invalid, one lap laid out again, no simple laps needed. The proven routes
take 86 to 256 s: 86 to 160 s in special missions, 121 to 256 s in all others, with the visits to other worlds. Creating a level alone takes 0.2 to 2.5 s on the PC with four threads. While
somebody plays, only two threads of low priority work on it, so it takes longer. A phone is slower. `BackgroundLevelSource`
therefore creates the next level on a thread of its own while the current one is played, and a message appears if the
player still has to wait.

## Adding a passage

One new class in `scripts/procedural/passages/` and one line in `PassageCatalog`. It must start and end on solid ground.
The tests play every passage at three difficulties. Raise `LevelGenerator.VERSION`.

## Surprise Director (design)

Summaries kept on the device (recent mechanics, deaths by cause, attempts per lap) would become a small bias for the choice
of passages. The bias has to be part of the level code, otherwise two players with the same seed would get different
levels. The director never touches the player's input and never picks outside what the route check allows.
