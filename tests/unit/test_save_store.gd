extends GutTest

const PATH: String = "user://test_save_store.json"

var _store: SaveStore


func before_each() -> void:
	_store = SaveStore.new(PATH)
	_store.delete()


func after_all() -> void:
	SaveStore.new(PATH).delete()


func _sample(level: int) -> SaveData:
	var data := SaveData.new()
	data.run_seed = 4_000_000_123
	data.level = level
	data.lap = 3
	data.deaths = 17
	data.time = 88.25
	data.collected = [4, 9, 12]
	data.glimmers = 250
	data.score = 1230
	data.points = 45_600
	data.stars = 14
	data.record = 57
	data.generator_version = 2
	data.hero = "luna"
	data.power = 4
	data.settings.music_level = 3
	data.settings.vibration = false
	data.settings.use_stick = true
	return data


func _write_text(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)


func test_first_start_has_fresh_data() -> void:
	assert_true(_store.read().is_fresh())


func test_everything_survives_a_round_trip() -> void:
	assert_true(_store.write(_sample(6)))
	assert_eq(_store.read().to_dictionary(), _sample(6).to_dictionary())


func test_damaged_file_falls_back_to_the_previous_version() -> void:
	_store.write(_sample(6))
	_store.write(_sample(7))
	for damage: String in ["", "{", "[]", FileAccess.get_file_as_string(PATH).replace("250", "999")]:
		_write_text(PATH, damage)
		assert_eq(_store.read().level, 6, "damage: '%s'" % damage.left(20))


func test_damaged_file_never_replaces_the_backup() -> void:
	_store.write(_sample(6))
	_store.write(_sample(7))
	_write_text(PATH, "broken")
	_store.write(_sample(8))
	_write_text(PATH, "broken")
	assert_eq(_store.read().level, 6)


func test_interrupted_write_is_ignored() -> void:
	_store.write(_sample(6))
	_write_text(PATH + ".tmp", "{\"version\": 1, \"bo")
	assert_eq(_store.read().level, 6)


func test_impossible_values_become_defaults() -> void:
	var data: SaveData = SaveData.from_dictionary({
		"level": -4.0, "lap": "two", "deaths": null, "time": NAN, "collected": [1.0, 1.0, -3.0, "x"], "glimmers": 12.0})
	assert_eq(data.level, 1)
	assert_eq(data.lap, 0)
	assert_eq(data.deaths, 0)
	assert_eq(data.time, 0.0)
	assert_eq(data.collected, [1] as Array[int])
	assert_eq(data.glimmers, 12)


func test_impossible_settings_become_defaults() -> void:
	var settings: GameSettings = SaveData.from_dictionary({"settings": {
		"music": 99.0, "sound": "loud", "shake": 0.0, "left": true, "size": -INF}}).settings
	assert_eq(settings.music_level, GameSettings.HIGHEST_LEVEL)
	assert_eq(settings.sound_level, GameSettings.new().sound_level)
	assert_eq(settings.button_size, GameSettings.new().button_size)
	assert_true(settings.screen_shake)
	assert_true(settings.left_handed)


func test_save_from_before_the_settings_screen_keeps_its_choices() -> void:
	var data: SaveData = SaveData.from_dictionary({"level": 5.0, "lap": 2.0, "music": false, "sound": true})
	assert_eq(data.level, 5)
	assert_eq(data.settings.music_level, 0)
	assert_gt(data.settings.sound_level, 0)
	assert_eq(data.generator_version, 0, "so the game knows that its levels were made differently")


func test_restarted_level_keeps_everything_earned_before() -> void:
	var data: SaveData = _sample(6)
	data.restart_level()
	assert_eq([data.lap, data.deaths, data.score, data.collected.size()], [0, 0, 0, 0])
	assert_eq([data.level, data.points, data.stars], [6, 45_600, 14])


func test_saving_in_the_background_writes_the_same() -> void:
	_store.write_soon(_sample(6))
	_store.write_soon(_sample(7))
	_store.finish()
	assert_eq(SaveStore.new(PATH).read().to_dictionary(), _sample(7).to_dictionary())
