extends GutTest
## Tricks that have grown up.

var _config: PlayerMotionConfig = LevelFixtures.motion()


func _get_tricks() -> Array[Passage]:
	return PassageCatalog.create_all().filter(func(passage: Passage) -> bool: return passage.kind == Passage.TRICK)


func test_every_grown_trick_can_be_finished() -> void:
	var grown: Array[Passage] = []
	for trick: Passage in _get_tricks():
		grown.append(GrownPassage.new(trick))
	assert_eq(PassageProver.new(_config).prove(grown), PackedStringArray())


func test_a_grown_trick_differs_from_the_one_the_player_knows() -> void:
	for trick: Passage in _get_tricks():
		var known: LevelDefinition = PassageProver.create_lap(trick, 50)
		var grown: LevelDefinition = PassageProver.create_lap(GrownPassage.new(trick), 50)
		assert_gt(grown.columns, known.columns, "%s has something more at its end" % trick.get_id())
