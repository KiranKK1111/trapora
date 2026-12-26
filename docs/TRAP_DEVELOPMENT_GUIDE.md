# Pieces and traps

Moving and reacting parts of a level are called pieces. 19 kinds exist; `GAMEPLAY_DESIGN.md` describes them. Creatures share
`FoeModel` and `FoeView`. Tricks share `PieceTrigger`: near, stepped on, in the air, or never, which is a bluff.

| Part | Responsibility |
|---|---|
| `PieceSpec` (Resource) | Type, place and numbers. Data only. |
| `PieceModel` (RefCounted) | The rules: position, whether it is solid, what touching it does |
| `PieceView` (Node2D) | Shows the state of the model. No rules. |
| `PieceTypes`, `PieceViews` | Map a type to its two classes |
| `PieceGroup` | Advances all pieces near the player |

The same model runs in the game and in the route finder.

## Adding a piece

1. Write the model. `reset()` has to restore the exact initial state, and `copy_state()` has to copy everything that changes.
2. Return a key from `get_state_key()` that differs whenever the piece would behave differently. A key that is too coarse
   makes the route finder miss ways through; one that is too fine makes it slow.
3. Write the view, and add one line each to `PieceTypes` and `PieceViews`.
4. Add a rule test in `tests/unit/test_foes_and_tricks.gd`. Tests there and in `test_presentation.gd` also check resetting,
   copying and drawing of every piece in `PieceTypes`.
5. Use it in a passage (see `PROCEDURAL_GENERATION.md`).
6. For a sound or effect, set `event` in the model and assign the event name in `scenes/gameplay/gameplay.tscn`.

## Rules for fairness

- Traps give a visible cue first, and the time to react is in the model as a constant.
- Tricks may surprise once. They always happen in the same way at the same place, so the next attempt can avoid them.
- A trick must not give itself away: same look as the harmless thing, no seams, no missing decoration only there.
- Player input is never swapped, delayed or dropped.
- After a respawn everything is back in its initial state.

## Ideas not built yet

Falling ceiling, gravity reversal, wind, ice.
