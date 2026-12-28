# Pieces and traps

Moving and reacting parts of a level are called pieces. 57 kinds exist; `GAMEPLAY_DESIGN.md` describes them. Creatures share
`FoeModel` and `FoeView`. Tricks share `PieceTrigger`: near, stepped on, in the air, or never, which is a bluff.

| Part | Responsibility |
|---|---|
| `PieceSpec` (Resource) | Type, place and numbers. Data only. |
| `PieceModel` (RefCounted) | The rules: position, whether it is solid, what touching it does |
| `PieceView` (Node2D) | Shows the state of the model. No rules. |
| `PieceTypes`, `PieceViews` | Map a type to its two classes |
| `PieceGroup` | Advances all pieces near the player |

The same model runs in the game and in the route finder.

## Kicks, signs, pranks and remarks

- **Kick:** a model that throws the player sideways returns the speed from `get_kick()`, together with its launch. The kick fades within
  0.35 s and never acts during a star rush. A passage has to leave room for the whole flight.
- **Sign:** `LapBuilder.sign_twice()` places one text for the first visit and another for later ones. The texts are in `SignView.TEXTS`.
- **Prank:** `PrankModel` marks an area and reports entering and leaving it. `JokeDirector` and `PrankScreen` show the joke. Only
  calm ground may lie in the area, because the player sees less there.
- **Remark:** lines per event are in `BanterLines`. Keep them short, kind and original.

## Swaps, time and once-only pieces

- **Swap:** a model that puts the player somewhere else returns the place from `get_warp()` in that one step. It has to be safe ground.
- **Time:** touching with `Contact.REWIND` ends the attempt without a defeat. `GameplaySession` turns the lap back. For the route finder
  it is as bad as dying.
- **Once only:** treasures, rifts and used clocks are remembered in `LevelRun.spent` and do not return after a defeat.
- **Other worlds:** a new one is a kind in `RiftBuilder`, a recipe in `generate_worlds.py` with `rift=True`, a song, its path in
  `rift_worlds` of `main.tscn` in the same order, and its order for the player in `Main.RIFT_ORDERS`.

- **Ground that moves:** a belt or ice returns the speed of its surface from `get_carry()`.

## Grown tricks, mixtures and rulers

- **Every trick grows up by itself.** `GrownPassage` swaps its two versions and adds a small surprise at its end. A new trick needs nothing for that.
- **Every trick is mixed by itself** with a cloud, mist, wind, dusk or a shadow (`DuoPassage`). Run `tools/procedural/try_duos.gd` after adding one, and list what fails in
  `DuoPassage.REFUSED`.
- **A trick of one world** is a method in `WorldTrickPassage`, called like its name in `NAMES`.
- **A ruler** extends `RulerModel`: three hits, and it can be hurt only at a moment that can be seen. Add it to `LevelGenerator.RULERS` with a title and an order for the
  player, and to `test_rulers.gd`.
- **A special mission** is a kind in `SpecialMission`, with a title and an order.

## In the water

- `PlayerProbe.in_water` tells whether the player swims. A swimmer is slower than a runner and cannot stop at once, so leave more time.
- Something kills exactly as far as it can be seen to reach. Keep the reach of a model and the size of its picture next to each other, with a
  test, as `PendulumModel.REACH` and `PendulumView.HEIGHT` are.
- Something that hunts must be slower than `PlayerMotionConfig.swim_speed` or lose its aim, as the shark does.
- New dangers go into `SeaBuilder`, one per section, always with a way over or under them.

## Tricks that change

`PieceSpec.round` says when a piece is there: `ALWAYS`, `FIRST` (until the player dies in this lap) or `AGAIN` (from then on).
A passage builds both versions side by side, for example with `LapBuilder.twisted_ground()`. The generator plays each lap in both
rounds and rejects it if one of them cannot be passed.

## Adding a piece

1. Write the model. `reset()` has to restore the exact initial state, and `copy_state()` has to copy everything that changes.
2. Return a key from `get_state_key()` that differs whenever the piece would behave differently. A key that is too coarse
   makes the route finder miss ways through; one that is too fine makes it slow.
3. Write the view, and add one line each to `PieceTypes` and `PieceViews`.
4. Add a rule test in `tests/unit/test_foes_and_tricks.gd` `test_slapstick.gd`, `test_wheels_and_warps.gd`, `test_sea_and_forest.gd` or `test_strange_places.gd`. Tests there and in `test_presentation.gd` also check resetting,
   copying and drawing of every piece in `PieceTypes`.
5. Use it in a passage (see `PROCEDURAL_GENERATION.md`).
6. If it can defeat the hero, choose how in `CatchScenes` (see `GRAPHICS_PIPELINE.md`). Without a choice the hero is thrown through the air.
   `test_catches.gd` plays the scene of every piece.
7. For a sound or effect, set `event` in the model and assign the event name in `scenes/gameplay/gameplay.tscn`.

## Rules for fairness

- Traps give a visible cue first, and the time to react is in the model as a constant.
- Tricks may surprise twice: on the first visit, and once more in their second version. From then on they always happen in the same
  way at the same place, so the next attempt can avoid them.
- A trick must not give itself away: same look as the harmless thing, no seams, no missing decoration only there.
- Player input is never delayed or dropped. It is swapped in one place only: inside dizzy mist, which is clearly visible.
- After a respawn everything is back in its initial state.

## Ideas not built yet

Real gravity reversal (now only the picture turns).
