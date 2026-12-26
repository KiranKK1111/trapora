# Procedural generation

Status: the generator and its route check work. The Surprise Director is still a design.

## Reproducing a level

The run seed, `LevelGenerator.VERSION` and the level number decide everything. The order in which levels are created does
not matter. `SeededRandom` belongs to the project, uses integers only and is pinned by a test. Another test pins one
complete level: if it fails, the version has to be raised.

## Pipeline

1. The level number gives a difficulty from 0 to 100 and the number of laps.
2. `LapBuilder` lays out a lap from left to right. The generator picks passages by weight, first level and kind.
   Tricks come from `SurpriseDeck`, which deals each one before any returns.
3. `LevelStructureValidator` checks the lap: bounds, overlaps, safe start.
4. `RouteFinder` plays the lap. If it finds no way, the lap is laid out again from the next seed, up to 6 times.
5. After that, a simple lap of small gaps and calm ground is used. It is played too.
6. The accepted laps are joined.

## The route finder

It searches with real moves (run, wait, jumps of three lengths) in `LevelSimulation`, the same simulation the game runs
on. A level is therefore tested against what is actually played, not against an approximation. During the search the
player is 5% slower and jumps 5% lower, so that a passable lap leaves a little room. Food has no effect.

What it does not prove: that a lap is fun, or that its difficulty feels right. People have to judge that.

## Measured on the development PC, 2026-12-23

166 levels of generator version 2 from fresh seeds: none invalid, no laps replaced, no simple laps needed. Creating a level
took 1.4 s on average and 2.3 s at worst, with six processes running at once. A phone is slower. `BackgroundLevelSource`
therefore creates the next level on a worker thread while the current one is played, and a message appears if the
player still has to wait.

## Adding a passage

One new class in `scripts/procedural/passages/` and one line in `PassageCatalog`. It must start and end on solid ground.
The tests play every passage at three difficulties. Raise `LevelGenerator.VERSION`.

## Surprise Director (design)

Summaries kept on the device (recent mechanics, deaths by cause, attempts per lap) would become a small bias for the choice
of passages. The bias has to be part of the level code, otherwise two players with the same seed would get different
levels. The director never touches the player's input and never picks outside what the route check allows.
