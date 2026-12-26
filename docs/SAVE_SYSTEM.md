# Save system

`SaveStore` keeps one JSON file, `user://progress.json`, with a version, a checksum and the data.

- **Writing:** to a temporary file, read back, then the old file becomes `.bak` and the new one takes its place. An
  interruption at any point leaves a readable file.
- **Reading:** the file, then the backup, then fresh data. A damaged file never replaces the backup.
- **Bad values** (wrong type, negative, not a number) fall back to defaults one by one.
- **When:** at level start, every lap, level completion, return to the title, leaving the app, choosing a hero, and changing a
  setting.
- **In the background:** level start and laps use `write_soon()`, because slow storage would make the picture stop while the
  player runs. Leaving the app writes at once. `finish()` waits for a running write.
- **Changing the format:** raise `SaveStore.VERSION` and convert older versions in `_read_file`. Today an unknown version
  counts as unreadable, so the first format change must bring its conversion.

The run seed is part of the save. It decides all levels of a player. Raising `LevelGenerator.VERSION` in an update also
changes the level a player is in the middle of. The save therefore names its generator version. If it is another one, the
level starts at its beginning; level number, points, stars and glimmers stay.

The chosen hero and the power are part of the save. An unknown hero, or none, becomes the first one.

`record` is the most missions ever finished. Secret heroes and the sixth power depend on it (`Milestones`), so they stay after "Start over". Saves without it
get it from their level number.

Settings are part of the save (`GameSettings`). Saves from before the settings screen keep their music and sound choice.
"Start over" in the settings creates a new seed and keeps the settings, the hero and the record.
