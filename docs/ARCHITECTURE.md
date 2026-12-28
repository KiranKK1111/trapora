# TRAPORA architecture

This document describes the intended design. `status.md` records which parts exist.

## 1. The decisions that shape everything

**The game runs on its own simulation.** `LevelSimulation` holds the rules of a level: motion, solid blocks, thorns and
moving pieces. It is a plain object that advances by a fixed step. Scene nodes only show its state. The route finder
searches in the same simulation, so a level that was proven possible is possible in the game. Godot's physics server is
not used for play. That also makes long levels cheap and results repeatable.

**A level is data.** A `LevelDefinition` fully describes a level. Handcrafted files and the generator both produce
one, and everything downstream (validation, assembly, play) treats them identically.

**One composition root.** `scenes/bootstrap/main.tscn` creates the services and passes them to whatever needs them.
There are no autoloads. The specification's sample tree lists `service_registry.gd` and `event_bus.gd`; both are
global mutable state, which Part 15 forbids, so signals and constructor or `setup()` injection replace them.

**A level is one screen tall and as wide as it needs to be.** The grid has 18 rows of 60-unit cells, 1080 units. The camera
follows sideways, and rises gently when the player climbs high. It shows the level 1.2 times enlarged. The window uses `canvas_items` stretch with `expand`, so a wider screen shows more of the level and
a taller one shows more scenery. This replaces the fixed camera of the specification (see `GAMEPLAY_DESIGN.md`).

**The bottom four rows are solid ground.** Thumbs rest there, so touch buttons do not cover anything that matters.

## 2. Layers

```mermaid
flowchart TD
  bootstrap --> gameplay & ui & procedural & persistence & heroes
  gameplay --> simulation & stage & player & input & android & audio & effects
  procedural --> validation & pieces & level
  validation --> simulation
  simulation --> pieces & player & level & input
  stage --> pieces & world & level
  pieces --> level
  player --> input & world & heroes
  heroes --> world
  ui --> input & android & world & heroes
  world --> audio
  effects --> world
```

An arrow means "may refer to". The picture shows the main ones; the full table is in `tests/unit/test_architecture.gd`,
which fails the build when a script breaks it or when the layers form a cycle.

| Module | Responsibility | Must not do |
|---|---|---|
| `core` | Playfield constants, parallel work, player probe, random generator, settings, frame rate check | Refer to any other module |
| `input` | Turn touches and keys into a `PlayerIntent` | Know about the player |
| `heroes` | Who can be played: looks, poses, animation | Change how a hero moves |
| `player` | Motion rules, state, power and star rush, showing the hero | Know about levels or UI |
| `level` | Level data, structural checks, level sources | Know who is playing it |
| `pieces` | Rules of moving and reacting parts | Know how they look |
| `simulation` | Play a level by the rules; sparks and thunder; notice laps, glimmers and the exit | Refer to nodes |
| `validation` | Find a way through a level | Change the level |
| `procedural` | Create levels | Accept a lap that was not played |
| `stage` | Show a level: blocks, pieces, lanterns, glimmers, door, and how the hero is caught (`catches/`) | Decide anything |
| `persistence` | Read and write progress | Know what the values mean |
| `world` | Theme data, loading and forgetting worlds, scenery, platform drawing, organic shapes | Affect collisions or rules |
| `audio` | Play sound cues and layered music | Know when to play them |
| `effects` | Play particle bursts from data in the light of the world, turn or darken the picture, show remarks | Know when to play them |
| `gameplay` | Run an attempt: start, die, retry, win, advance; count points; answer events with sound, effects, jokes and music | Contain level-specific behaviour |
| `ui` | Title, hero choice, settings, touch controls, HUD, overlays | Decide game rules |
| `android` | Lifecycle, haptics, safe area | Refer to gameplay |

## 3. Contracts

GDScript has no interfaces. Contracts are `@abstract` classes with typed methods, kept to one purpose each, and only
introduced when a second implementation (or a test double) exists.

| Specification name | Contract | Phase |
|---|---|---|
| - | `PlayerInputSource.poll() -> PlayerIntent` | 1 |
| ILevelGenerator | `LevelSource.get_level(number) -> LevelDefinition`, implemented by `LevelGenerator` and `BackgroundLevelSource` | 5 |
| ITrap, IActivatable | `PieceModel` (rules) and `PieceView` (appearance) | 3 |
| - | `Passage.build(builder, random, difficulty)` | 5 |
| ILevelValidator | `LevelStructureValidator` and `RouteFinder`, plain classes | 7 |
| IAudioService | `SoundSystem`, a plain class. It becomes a contract if a second implementation appears. | 2 |
| ISaveRepository | `SaveStore`, a plain class | 9 |
| IPlayerAbility | `PlayerAbility` | When the first ability is designed |

## 4. Scenes and ownership

```text
Main (main.tscn, composition root)
  LifecycleMonitor, SoundSystem
  Gameplay (gameplay.tscn, GameplaySession)
    PlayfieldCamera          follows, looks ahead, shakes briefly on impact
    WorldStage               holds the backdrop of the current WorldTheme, in Parallax2D layers
    LevelHost                holds exactly one LevelRuntime
      LevelRuntime           built by LevelAssembler, freed on level change
        PlatformSkin, WaterBody per lake, SpikeStrip, PieceView per piece, LapLantern per lap, GlimmerField, ExitDoor
    Player (player.tscn)     kept across attempts and levels
      PlayerView
    EffectPlayer             reused particle emitters
    Feedback                 turns game events into sound, particles, shake and vibration
    JokeDirector             times remarks, screen pranks and tumbling
  Hud (hud.tscn, CanvasLayer)
    TouchControls, PowerMeter, PauseOverlay, ResultCard, labels
  TitleScreen, HeroesScreen, SettingsScreen, ScreenTransition
```

- The parent creates, injects into and frees its children. Children report upward with signals and never look up
  the tree.
- The player survives a retry, so retrying loads and allocates nothing significant.
- A `LevelRun` holds everything that belongs to one level in play. When a rift swallows the player, `GameplaySession` puts the run aside,
  out of the tree, and opens a second one. Afterwards the first goes on exactly where it was. The arena of a ruler behind the exit works the same way.
- A level change frees the old `LevelRuntime` before the new one is added.

## 5. Resources

| Resource | Contents |
|---|---|
| `PlayerMotionConfig` | Speeds, acceleration, jump height and time, swimming, forgiveness windows |
| `ControlConfiguration` | Scheme, size, opacity, offsets, left-handed layout, haptics |
| `LevelDefinition` | Size, spawn, exit, laps, platforms, thorns, pieces, glimmers, waters (all in cells), the levels behind its rifts, the arena behind its exit, its mood (night, storm, dark, shaking), and how many tricks are new |
| `PieceSpec` | Type, place, travel, period, phase, variant and reach of a piece, and in which round it appears |
| `HeroDefinition` | Colours, hair, clothes and extras of a hero |
| `WorldTheme` | Colours, decoration, backdrop scene and music of a world |
| `MusicTrack` | The three layers of a song |
| `SoundCue`, `EffectDefinition` | One sound with variations; one particle burst |

Resources are read-only at run time. State that changes lives in the object that uses it. Scripts use `snake_case`
files and `PascalCase` class names; resources live in `resources/<module>/`.

**Threads.** Long work runs on threads of its own, through `ParallelWork` and `BackgroundLevelSource`. Godot's shared pool is only for loading and
other short tasks, and nothing in it may wait for the pool: it has just as many threads as the processor has cores.

## 6. Error handling

- A mistake in the code is an `assert`, which stops debug builds.
- Bad data (a level or a save file) is an expected case. The caller learns about it and chooses a fallback. An invalid level is reported and never started.
- Android features that a device lacks do nothing quietly, because the game must still play.

## 7. Risks and constraints

| # | Risk | Response |
|---|---|---|
| 1 | Godot physics is not guaranteed to give identical results on every CPU, so it cannot anchor level checks. | The game does not use it for play. Generation uses integers; play and checks share one simulation. |
| 2 | **The specification conflicts with itself:** a level must be reproducible from seed, versions and environment, yet the Surprise Director must react to player history. | The director outputs a small quantised `DirectorBias`. It becomes a fifth part of the level code. See `PROCEDURAL_GENERATION.md`. |
| 3 | GDScript may be too slow to check levels on a cheap phone. | Bounded attempts and a thread that prepares the next level during play. **Not yet measured on a phone.** |
| 4 | "Fair" and "enjoyable" cannot be proved by code. | Automated rules cover feasibility and reaction time. People have to judge fun in Phases 2 and 4. |
| 5 | No physical Android device is available. | An emulator covers behaviour. Touch feel, haptics and performance stay marked unverified. |
| 6 | Mobile renderer needs Vulkan. Older devices fall back to OpenGL, where lighting and glow can differ. | Every effect needs a readable version without glow. Gameplay cues never depend on lighting. |
| 7 | Physics runs at 60 steps per second while displays run at 90 or 120 Hz. | Physics interpolation is on, and teleports reset it. |
| 8 | Artwork and audio for many worlds are a lot of work. | Everything is drawn by code and the music is recorded by a script, from shared parts and one recipe per world. Thirty worlds exist, and six behind the rifts. |
| 9 | The package identifier cannot change after the first Play release. | The owner confirmed `com.trapora.game` on 2026-12-23. |
| 10 | Many small shapes cost one draw call each, up to 2,100 per frame. | `PolygonBatch` joins them: 227 at most in the measured levels. |
| 11 | Thirty worlds would not fit into the memory of a weak phone at once. | `WorldLibrary` keeps two. Memory stays the same however many worlds exist. |
