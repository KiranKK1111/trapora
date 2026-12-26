# Testing

## Running

```powershell
tools/check_project.ps1   # imports the project and checks all scripts and shaders in four parallel parts; any error or warning fails
tools/run_tests.ps1       # runs the project check, then every test file, as many at once as there are processors, 1 to 2.5 minutes
.toolchain/godot/Godot_v4.8-stable_win64_console.exe --path . --script res://tools/capture_screens.gd
                          # saves pictures at three screen shapes to build/screens
```

## Levels of test

| Folder | Checks | Uses |
|---|---|---|
| `tests/unit` | Motion, simulation and piece rules, laps, saving, touch logic, module dependencies | No scene |
| `tests/procedural` | Generated levels: repeatable, valid, possible from start to exit; every passage, sea, special mission, ruler and world behind a rift; the plan of tricks | Takes the longest |
| `tests/integration` | Real scenes: dying, laps, continuing, camera, loading worlds, drawing every world and hero, and a generated level finished by its proven route | Scripted input |
| `tests/regression` | One test per bug found | Named after the bug |

A test folder is created when it has a test in it.

`PassageProver` in `tests/support` proves passages in parallel: at three difficulties, both times, and in a star rush. `RulerFighter` beats every ruler by looking
a moment ahead. There are too many mixtures of tricks to prove all of them in every run, so the tests take 30. After a change to a
piece or a passage, prove all of them, split into parts that run at the same time:

```powershell
.toolchain/godot/Godot_v4.8-stable_win64_console.exe --headless --path . -s res://tools/procedural/try_duos.gd -- 0 8        # part 0 of 8
.toolchain/godot/Godot_v4.8-stable_win64_console.exe --headless --path . -s res://tools/procedural/try_duos.gd -- 0 8 grown  # the grown ones
```

Pairs that cannot work belong into `DuoPassage.REFUSED`.

## Rules

- Input is scripted through `PlayerInputSource`, so tests drive the game exactly as a player does.
- Expected values come from the specification or configuration, not from copying what the code printed.
- Tests run at a fixed 60 steps per second and as fast as the machine allows, so results do not depend on timing.
- Every bug gets a failing test before its fix.
- A result counts only if the command was run. Record it in `status.md`.

## Like a small phone

A PC has more threads than a phone, which can hide a deadlock. After a change to loading or threads, run all tests once more with this
in a file `override.cfg` in the project folder, and delete it afterwards:

```ini
[threading]

worker_pool/max_threads=4
```

## What automated tests cannot show

Whether movement feels good, whether a level is funny, and anything in the physical device list in
`ANDROID_DESIGN.md`.

## Pictures of real play

`tools/capture_screens.gd` lets the route finder's own input play a level in the real game and saves a picture every few
seconds. After `--`, give `title` or a level number. Several can run at once, but not while the tests run.
The pictures in `README.md` were chosen from these and are in `docs/images`.
