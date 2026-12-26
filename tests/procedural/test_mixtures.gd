extends GutTest
## Two tricks that work together.

## There are hundreds of mixtures, so only some are proven here. tools/procedural/try_duos.gd proves all of them.
const MIXTURES: int = 30

var _config: PlayerMotionConfig = LevelFixtures.motion()


func _get_tricks() -> Array[Passage]:
	return PassageCatalog.create_all().filter(func(passage: Passage) -> bool: return passage.kind == Passage.TRICK)


func test_mixtures_can_be_finished() -> void:
	var random := SeededRandom.new(20)
	var tricks: Array[Passage] = _get_tricks()
	var duos: Array[Passage] = []
	while duos.size() < MIXTURES:
		var trick: Passage = tricks[random.between(0, tricks.size() - 1)]
		var air: DuoPassage.Air = (duos.size() % DuoPassage.TOTAL) as DuoPassage.Air
		if DuoPassage.is_possible(trick, air):
			duos.append(DuoPassage.new(GrownPassage.new(trick) if duos.size() % 2 == 1 else trick, air))
	assert_eq(PassageProver.new(_config).prove(duos), PackedStringArray())


func test_refused_mixtures_name_real_tricks() -> void:
	var names: PackedStringArray = []
	for trick: Passage in _get_tricks():
		names.append(trick.get_id())
	for air: int in DuoPassage.REFUSED:
		for refused: String in DuoPassage.REFUSED[air]:
			assert_true(names.has(refused), refused)
	for passage: Passage in PassageCatalog.create_all():
		names.append(passage.get_id())
	for listed: String in SpecialMission.SHAKY + SpecialMission.CROWDED:
		assert_true(names.has(listed), listed)
