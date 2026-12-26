extends GutTest
## Bug found 2026-12-23 on Android: the seed of a new player was always 1, because randi_range() overflowed with a
## 32 bit limit. Everybody would have played the same "endless" levels.

const PATH: String = "user://test_run_seed.json"
const SEQUENCE: LevelSequence = preload("res://tests/fixtures/levels/practice_sequence.tres")


func after_all() -> void:
	SaveStore.new(PATH).delete()


func test_new_players_get_different_seeds() -> void:
	var seeds: Dictionary[int, bool] = {}
	for index: int in 4:
		SaveStore.new(PATH).delete()
		var main: Main = (load("res://scenes/bootstrap/main.tscn") as PackedScene).instantiate()
		main.save_store = SaveStore.new(PATH)
		main.level_source = HandcraftedLevelSource.new(SEQUENCE)
		add_child(main)
		seeds[SaveStore.new(PATH).read().run_seed] = true
		main.free()
	assert_eq(seeds.size(), 4)
	assert_false(seeds.has(0))
