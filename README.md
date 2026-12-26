# TRAPORA

*Every Step Has a Surprise.* An Android platformer with endless scrolling levels in eight worlds, full of tricks. After a defeat, play goes on from the last lap.

**Play it:** open <https://github.com/KiranKK1111/trapora/releases/latest/download/trapora.apk> on an Android phone.

Early development. [status.md](status.md) lists what works today.

## Start

Windows, in PowerShell, from the project folder:

```powershell
tools/setup_toolchain.ps1   # once: downloads Godot 4.8, export templates and a JDK (about 1.6 GB)
tools/run_tests.ps1         # checks the project and runs all tests
.toolchain/godot/Godot_v4.8-stable_win64.exe --path .    # play on the desktop
```

If PowerShell blocks the scripts, start them with `powershell -ExecutionPolicy Bypass -File <script>`.

Desktop keys: A/D or arrows to move, Shift to walk, Space or Up to jump, Escape to pause.
To build for Android, follow [docs/ANDROID_DESIGN.md](docs/ANDROID_DESIGN.md).

## Documents

| Document | Contents |
|---|---|
| [Trapora.md](Trapora.md) | Master specification |
| [docs/GAMEPLAY_DESIGN.md](docs/GAMEPLAY_DESIGN.md) | Levels, laps, pieces, and what the owner changed in the specification |
| [docs/SAVE_SYSTEM.md](docs/SAVE_SYSTEM.md) | What is saved, when, and how it survives damage |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Modules, contracts, scenes, risks |
| [docs/SOLID_PRINCIPLES.md](docs/SOLID_PRINCIPLES.md) | Coding rules |
| [docs/ANDROID_DESIGN.md](docs/ANDROID_DESIGN.md) | Android setup, build and device behaviour |
| [docs/GRAPHICS_PIPELINE.md](docs/GRAPHICS_PIPELINE.md) | Art direction, and how to make art and audio |
| [docs/PROCEDURAL_GENERATION.md](docs/PROCEDURAL_GENERATION.md) | Level generator design |
| [docs/TRAP_DEVELOPMENT_GUIDE.md](docs/TRAP_DEVELOPMENT_GUIDE.md) | Trap framework design |
| [docs/RELEASE_GUIDE.md](docs/RELEASE_GUIDE.md) | How changes are tested and published, version numbers, signing |
| [docs/TESTING.md](docs/TESTING.md) | How to test, and what tests cannot show |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Phases and their exit tests |
| [docs/ENVIRONMENT_ASSESSMENT.md](docs/ENVIRONMENT_ASSESSMENT.md) | Starting point of the project |

Third-party: [GUT](https://github.com/bitwes/Gut) 9.7.1 (MIT) in `addons/gut`, for tests only, and the Fredoka font
(SIL Open Font License, `assets/fonts/OFL.txt`). All other artwork and audio is original. TRAPORA itself is under the [MIT licence](LICENSE).
