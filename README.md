# TRAPORA

**A jumping game for Android where every step has a surprise.**

![The TRAPORA title screen, with the Play button](docs/images/title.jpg)

You are Pip, a little seed. Run, jump and reach the door at the end of each level.
It sounds easy, but the ground may fall away, the fruit may bite, and the door may run off.

## Get the game

You need a phone or tablet with Android 7 or newer.

1. On your phone, tap **[Download TRAPORA](https://github.com/KiranKK1111/trapora/releases/latest/download/trapora.apk)**.
2. Open the downloaded file. If Android asks, allow your browser to install apps.
3. Tap **Install**, then open the game.

Android may warn you because the game does not come from the Play Store.
The game is free, has no ads and works without internet.

**To update,** download it again and install it over the old one. Your progress stays.

## How to play

![Pip jumping across floating platforms, with the buttons on the screen](docs/images/play.jpg)

| Button | What it does |
|---|---|
| Left and right arrows | Run left and right |
| Up arrow | Jump. Hold it longer to jump higher. |
| Two bars, top right | Pause |

- **Jump on creatures** to squash them. Touching them from the side hurts.
- **Light the lanterns.** If you lose, you go on from the last lantern, not from the start.
- **Eat what you find.** A berry protects you from one hit, a star makes you unbeatable for a few seconds, and a dandelion lets you jump again in the air.
- **Collect the sparkles** for points. Each level can earn you up to 3 stars.

## Trust nothing

| ![A stone with an angry face slams down next to Pip](docs/images/trick_crusher.jpg) | ![A yellow door with a shocked face, next to Pip](docs/images/trick_fake_exit.jpg) |
|---|---|
| **Sleeping stones** wake up and slam down. | **Fake doors** laugh at you and disappear. |
| ![An apple with teeth and legs runs after Pip](docs/images/trick_fruit.jpg) | ![A door on two legs runs away from Pip](docs/images/trick_runaway_exit.jpg) |
| **Hungry fruit** grows legs and chases you. | **Shy doors** run away when you come close. |

There are more, but we won't spoil them.

## Eight worlds, endless levels

Every level is new, and the levels never run out. Each world has its own look and music.

| ![Lanternwood: a forest at dusk](docs/images/world_lanternwood.jpg) | ![Sugarmelt: a land of sweets](docs/images/world_sugarmelt.jpg) |
|---|---|
| ![Frosthollow: snow under northern lights](docs/images/world_frosthollow.jpg) | ![Cloudreach: islands in a bright sky](docs/images/world_cloudreach.jpg) |
| ![Glowcap Caverns: caves with glowing mushrooms](docs/images/world_glowcap_caverns.jpg) | ![Gearhaven: a city of clocks and gears](docs/images/world_gearhaven.jpg) |
| ![Emberdeep: volcanoes at sunset](docs/images/world_emberdeep.jpg) | ![Starfall Rift: crystals and planets](docs/images/world_starfall_rift.jpg) |

## Questions

**Can I change the controls?** Yes. Tap the gear on the title screen. You can make the buttons bigger, swap their sides or steer with a stick. You can also change the music, sounds and vibration there.

**Is there an iPhone version?** No, only Android.

**I found a problem. What now?** [Tell us here](https://github.com/KiranKK1111/trapora/issues), and say which phone you have.

## For developers

TRAPORA is made with [Godot](https://godotengine.org) 4.8. To run it on a Windows PC, open PowerShell in the project folder:

```powershell
powershell -ExecutionPolicy Bypass -File tools/setup_toolchain.ps1   # once, downloads about 1.6 GB
.toolchain/godot/Godot_v4.8-stable_win64.exe --path .                # starts the game
powershell -ExecutionPolicy Bypass -File tools/run_tests.ps1         # runs all tests
```

Keys: arrows to move, Space to jump, Escape to pause.

| I want to | Read |
|---|---|
| See what works and what is planned | [status.md](status.md) |
| Understand how the game works | [Gameplay](docs/GAMEPLAY_DESIGN.md) and [architecture](docs/ARCHITECTURE.md) |
| Add a trap | [Trap guide](docs/TRAP_DEVELOPMENT_GUIDE.md) |
| Build the app or publish a version | [Android](docs/ANDROID_DESIGN.md) and [releases](docs/RELEASE_GUIDE.md) |
| Find everything else | [All documents](docs) |

## Licence

TRAPORA is free to use and share under the [MIT licence](LICENSE). It uses the [Fredoka](assets/fonts/OFL.txt) font (Open Font License) and, for tests only, [GUT](https://github.com/bitwes/Gut) (MIT).
