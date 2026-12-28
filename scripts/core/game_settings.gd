class_name GameSettings
extends RefCounted
## Everything the player can choose. Levels go from 0 to 10.

const HIGHEST_LEVEL: int = 10

var music_level: int = 8
var sound_level: int = 8
var vibration: bool = true
var screen_shake: bool = true
## Light effects and foreground scenery. Costs speed on old phones.
var rich_graphics: bool = true
## Whether the game has found out if the device is fast enough for them, or the player has decided.
var is_graphics_decided: bool = false
var use_stick: bool = false
var left_handed: bool = false
var button_size: int = 4
var button_opacity: int = 5
## A line of numbers at the top of the screen that says how smoothly the game runs.
var show_speed: bool = false


func to_dictionary() -> Dictionary[String, Variant]:
	return {
		"music": music_level, "sound": sound_level, "vibration": vibration, "shake": screen_shake, "rich": rich_graphics,
		"decided": is_graphics_decided,
		"stick": use_stick, "left": left_handed, "size": button_size, "opacity": button_opacity, "speed": show_speed,
	}


## Reads what is usable. Everything else keeps its default.
static func from_dictionary(values: Dictionary) -> GameSettings:
	var settings := GameSettings.new()
	settings.music_level = _read_level(values, "music", settings.music_level)
	settings.sound_level = _read_level(values, "sound", settings.sound_level)
	settings.button_size = _read_level(values, "size", settings.button_size)
	settings.button_opacity = _read_level(values, "opacity", settings.button_opacity)
	settings.vibration = _read_flag(values, "vibration", true)
	settings.screen_shake = _read_flag(values, "shake", true)
	settings.rich_graphics = _read_flag(values, "rich", true)
	settings.is_graphics_decided = _read_flag(values, "decided", false)
	settings.use_stick = _read_flag(values, "stick", false)
	settings.left_handed = _read_flag(values, "left", false)
	settings.show_speed = _read_flag(values, "speed", false)
	return settings


static func _read_level(values: Dictionary, key: String, default: int) -> int:
	var value: Variant = values.get(key)
	return clampi(int(value as float), 0, HIGHEST_LEVEL) if value is float and is_finite(value as float) else default


static func _read_flag(values: Dictionary, key: String, default: bool) -> bool:
	var value: Variant = values.get(key)
	return value as bool if value is bool else default
