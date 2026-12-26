# Save system

`SaveStore` keeps one JSON file, `user://progress.json`, with a version, a checksum and the data.

- **Writing:** to a temporary file, read back, then the old file becomes `.bak` and the new one takes its place. An
  interruption at any point leaves a readable file.
- **Reading:** the file, then the backup, then fresh data. A damaged file never replaces the backup.
- **Bad values** (wrong type, negative, not a number) fall back to defaults one by one.
- **When:** at level start, every lap, level completion, return to the title, leaving the app, and changing a setting.
- **Changing the format:** raise `SaveStore.VERSION` and convert older versions in `_read_file`. Today an unknown version
  counts as unreadable, so the first format change must bring its conversion.

The run seed is part of the save. It decides all levels of a player. Raising `LevelGenerator.VERSION` in an update also
changes the level a player is in the middle of. The save therefore names its generator version. If it is another one, the
level starts at its beginning; level number, points, stars and glimmers stay.

Settings are part of the save (`GameSettings`). Saves from before the settings screen keep their music and sound choice.
"Start over" in the settings creates a new seed and keeps the settings.
