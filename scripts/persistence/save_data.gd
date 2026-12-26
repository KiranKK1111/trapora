class_name SaveData
extends RefCounted
## Everything the game remembers between sessions.

## Decides the whole endless series of levels of this player.
var run_seed: int = 0
var level: int = 1
var lap: int = 0
var deaths: int = 0
var time: float = 0.0
## Glimmers already collected in the current level.
var collected: Array[int] = []
## Glimmers from finished levels.
var glimmers: int = 0
## Points in the current level, and from finished levels.
var score: int = 0
var points: int = 0
## Stars earned in finished levels.
var stars: int = 0
## The most missions ever finished. Secrets stay unlocked, even after starting over.
var record: int = 0
## The generator that made the current level. Another version makes other levels from the same seed.
var generator_version: int = 0
## The chosen hero, and the power the player has in the current level.
var hero: String = ""
var power: int = 0
var settings := GameSettings.new()


func is_fresh() -> bool:
	return level == 1 and lap == 0


func to_dictionary() -> Dictionary[String, Variant]:
	return {
		"run_seed": run_seed, "level": level, "lap": lap, "deaths": deaths, "time": time, "collected": collected,
		"glimmers": glimmers, "score": score, "points": points, "stars": stars, "record": record, "hero": hero, "power": power, "generator": generator_version,
		"settings": settings.to_dictionary(),
	}


## Reads what is usable. A missing, mistyped or impossible value keeps its default.
static func from_dictionary(values: Dictionary) -> SaveData:
	var data := SaveData.new()
	data.run_seed = _read_int(values, "run_seed", 0, 0)
	data.level = _read_int(values, "level", 1, 1)
	data.lap = _read_int(values, "lap", 0, 0)
	data.deaths = _read_int(values, "deaths", 0, 0)
	var seconds: Variant = values.get("time")
	if seconds is float and is_finite(seconds as float):
		data.time = maxf(seconds as float, 0.0)
	data.glimmers = _read_int(values, "glimmers", 0, 0)
	var indexes: Variant = values.get("collected")
	if indexes is Array:
		for index: Variant in indexes as Array:
			if index is float and (index as float) >= 0.0 and not data.collected.has(int(index as float)):
				data.collected.append(int(index as float))
	data.score = _read_int(values, "score", 0, 0)
	data.points = _read_int(values, "points", 0, 0)
	data.stars = _read_int(values, "stars", 0, 0)
	data.record = maxi(_read_int(values, "record", 0, 0), data.level - 1)
	data.power = _read_int(values, "power", 0, 0)
	if values.get("hero") is String:
		data.hero = values.get("hero") as String
	data.generator_version = _read_int(values, "generator", 0, 0)
	if values.get("settings") is Dictionary:
		data.settings = GameSettings.from_dictionary(values.get("settings") as Dictionary)
	else:
		# Saved before there was a settings screen.
		if values.get("music") == false:
			data.settings.music_level = 0
		if values.get("sound") == false:
			data.settings.sound_level = 0
	return data


## Goes back to the start of the level, for example because the level is no longer the same.
func restart_level() -> void:
	lap = 0
	deaths = 0
	time = 0.0
	score = 0
	collected.clear()


## JSON has only one number type, so whole numbers arrive as float.
static func _read_int(values: Dictionary, key: String, lowest: int, default: int) -> int:
	var value: Variant = values.get(key)
	if value is float and is_finite(value as float) and (value as float) >= lowest:
		return int(value as float)
	return default
