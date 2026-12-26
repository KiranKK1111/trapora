extends GutTest
## Worlds are loaded when they are needed and forgotten afterwards.

const MAIN: PackedScene = preload("res://scenes/bootstrap/main.tscn")
const PATHS: Array[String] = ["res://resources/worlds/petalgrove.tres", "res://resources/worlds/voltville.tres", "res://resources/worlds/honeydrip.tres"]


func test_levels_take_turns_through_the_worlds() -> void:
	var library := WorldLibrary.new(PATHS)
	assert_eq(library.get_count(), 3)
	assert_eq(library.get_world(1).id, &"petalgrove")
	assert_eq(library.get_world(3).id, &"honeydrip")
	assert_eq(library.get_world(4).id, &"petalgrove", "after the last world the first one returns")


func test_a_prepared_world_is_handed_out() -> void:
	var library := WorldLibrary.new(PATHS)
	library.prepare(2)
	library.prepare(2)
	assert_eq(library.get_world(2).id, &"voltville")
	library.prepare(3)
	library.finish()


func test_only_two_worlds_stay_in_memory() -> void:
	var library := WorldLibrary.new(PATHS)
	library.get_world(2)
	library.get_world(3)
	var old: WeakRef = weakref(library.get_world(1))
	assert_true(is_instance_valid(old.get_ref() as Object))
	library.keep_only(2)
	assert_false(is_instance_valid(old.get_ref() as Object), "the first world is gone")
	assert_true(ResourceLoader.has_cached(PATHS[1]))
	assert_true(ResourceLoader.has_cached(PATHS[2]))


func test_the_game_has_thirty_different_worlds() -> void:
	var main: Main = autofree(MAIN.instantiate())
	var seen: Dictionary[String, bool] = {}
	for path: String in main.worlds:
		assert_true(ResourceLoader.exists(path), path)
		seen[path] = true
	assert_eq(seen.size(), 30)
	assert_eq(main.rift_worlds.size(), RiftBuilder.TOTAL, "and one behind every kind of rift")
	for path: String in main.rift_worlds:
		assert_true(ResourceLoader.exists(path), path)
		seen[path] = true
	assert_eq(seen.size(), 30 + RiftBuilder.TOTAL)
	for path: String in seen:
		assert_false(ResourceLoader.has_cached(path) and path not in PATHS, "%s is not loaded with the game" % path)
