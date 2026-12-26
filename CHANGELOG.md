# Changelog

## 0.1.0 (unreleased)

### Added
- Godot 4.8 project with enforced static typing, tests, toolchain scripts and an Android debug preset.
- Player movement with variable jump height, coyote time and jump buffering.
- Touch controls: fixed buttons or floating stick, multi-touch, left-handed layout, size and position settings.
- Single-screen levels loaded from data files, with structural checks before play.
- Exit door, spikes, falling, instant retry, level advance and pause.
- Three practice levels without traps.
- Lanternwood, the first world: animated sky, mist, forest, fireflies, mossy platforms, thorns and a glowing exit.
- Pip, the player character, with movement-driven animation.
- Original music and sound effects, synthesised by `tools/audio/generate_audio.py`.
- Title screen, result card, pause menu, screen transitions, app icon and splash screen.
- Scripts for installing the Android SDK and building APKs for phones and the emulator.

- Sixteen new kinds of level section: ground that falls or slides away, thorns that chase or flee, crushers, invisible
  blocks, spring ground, mimics, fake exits, and an exit that runs away.
- Creatures to stomp: beetles, hopping seed frogs, moths and spitting plants.
- Food: a berry shields from one hit, a star makes invincible, a dandelion gives a second jump. Gift boxes, some of them nasty.
- Points, series of stomps, up to three stars per level, and a shield for every 25 glimmers.
- Three more worlds: Sugarmelt, Gearhaven and Starfall.
- A song of its own for every world and the title. Drums and a second voice join as a level gets more exciting.
- Settings: volumes, vibration, screen shake, light effects, stick or buttons, left-handed layout, button size and
  visibility, starting over.
- New animated title with a living logo, and a start picture that fills the screen.
- Light shafts, glow, foreground plants and detailed ground. Devices that are too slow for them turn them off by themselves.

- Every change on GitHub is tested, and every change to `main` is published as a new version.

### Changed
- Levels have 5 to 7 laps. A saved level from an earlier version starts at its beginning.
- Decoration keeps away from thorns, and the top bar is readable on a bright sky.
- Levels are now long, scroll sideways and never run out. They replace the single-screen levels, as the owner decided.
- A defeat leads back to the last lap lantern. Progress is saved and continues after closing the game.
- Four more worlds with their own scenery and music: Frosthollow, Cloudreach, Glowcap Caverns and Emberdeep.
- Rafts, loose stones, mushrooms, beetles, hidden thorns, falling pods and collectible glimmers.
- Every generated lap is played by a route finder before a player sees it.
- The game runs on its own simulation instead of the physics server.

### Fixed
- Beetles could step slightly beyond their ground.
- Every new player would have got the same levels, because the random seed overflowed.
- Jumping over the exit door left the player stuck behind it.
- A respawned player could die a second time, or finish the next level at once, by touching its old surroundings.
- The back gesture paused and resumed at once on Android 16, which reports one press twice.
- The opening screen transition swallowed the first touches of a level.
