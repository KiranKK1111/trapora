extends GutTest
## The trick that belongs to each world, new and grown up.

var _config: PlayerMotionConfig = LevelFixtures.motion()


func _get_tricks(is_grown: bool) -> Array[Passage]:
	var tricks: Array[Passage] = []
	for world: int in LevelGenerator.WORLDS:
		var trick := WorldTrickPassage.new(world)
		tricks.append(GrownPassage.new(trick) if is_grown else trick)
	return tricks


func test_every_world_has_a_trick_of_its_own() -> void:
	var names: Dictionary[StringName, bool] = {}
	for trick: Passage in _get_tricks(false):
		names[trick.get_id()] = true
	assert_eq(names.size(), LevelGenerator.WORLDS)
	var main: Main = (load("res://scenes/bootstrap/main.tscn") as PackedScene).instantiate()
	assert_eq(main.worlds.size(), LevelGenerator.WORLDS)
	main.free()


func test_every_world_trick_can_be_finished() -> void:
	assert_eq(PassageProver.new(_config).prove(_get_tricks(false)), PackedStringArray())


func test_every_world_trick_can_be_finished_when_it_has_grown() -> void:
	assert_eq(PassageProver.new(_config).prove(_get_tricks(true)), PackedStringArray())
