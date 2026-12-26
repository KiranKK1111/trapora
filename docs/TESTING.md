# Testing

## Running

```powershell
tools/check_project.ps1   # imports the project; any script error or warning fails
tools/run_tests.ps1       # runs the project check, then every test file in parallel, about 25 s
.toolchain/godot/Godot_v4.8-stable_win64_console.exe --path . --script res://tools/capture_screens.gd
                          # saves pictures at three screen shapes to build/screens
```

## Levels of test

| Folder | Checks | Uses |
|---|---|---|
| `tests/unit` | Motion, simulation and piece rules, laps, saving, touch logic, module dependencies | No scene |
| `tests/procedural` | Generated levels: repeatable, valid, possible from start to exit; every passage | Takes the longest |
| `tests/integration` | Real scenes: dying, laps, continuing, camera, and a generated level finished by its proven route | Scripted input |
| `tests/regression` | One test per bug found | Named after the bug |

A test folder is created when it has a test in it.

## Rules

- Input is scripted through `PlayerInputSource`, so tests drive the game exactly as a player does.
- Expected values come from the specification or configuration, not from copying what the code printed.
- Tests run at a fixed 60 steps per second and as fast as the machine allows, so results do not depend on timing.
- Every bug gets a failing test before its fix.
- A result counts only if the command was run. Record it in `status.md`.

## What automated tests cannot show

Whether movement feels good, whether a level is funny, and anything in the physical device list in
`ANDROID_DESIGN.md`.

## Pictures of real play

`tools/capture_screens.gd` lets the route finder's own input play a level in the real game and saves a picture every few
seconds. After `--`, give `title` or a level number. Several can run at once.
The pictures in `README.md` were chosen from these and are in `docs/images`.
