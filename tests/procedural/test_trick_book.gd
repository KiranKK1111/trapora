extends GutTest
## The plan of tricks: always something new, and nothing comes back too soon.

const PLAYERS: Array[int] = [5, 20261223, 987654321]


func _create_book(run_seed: int) -> TrickBook:
	return TrickBook.new(run_seed, PassageCatalog.create_all().filter(func(passage: Passage) -> bool: return passage.kind == Passage.TRICK))


func _get_names(book: TrickBook, number: int) -> Array[StringName]:
	var names: Array[StringName] = []
	for passage: Passage in book.deal(number):
		names.append(passage.get_id())
	return names


func test_every_set_of_five_levels_brings_new_kinds_of_tricks() -> void:
	for run_seed: int in PLAYERS:
		var book: TrickBook = _create_book(run_seed)
		assert_between(book.get_kind_count(1), 10, 16, "a few to begin with")
		var before: int = book.get_kind_count(1)
		for last: int in range(5, 301, SpecialMission.EVERY):
			var now: int = book.get_kind_count(last)
			assert_gt(now, before + 2, "levels up to %d for player %d" % [last, run_seed])
			before = now
		assert_gt(book.get_kind_count(100), 180)


func test_new_tricks_are_really_played() -> void:
	var book: TrickBook = _create_book(PLAYERS[0])
	var met: Dictionary[StringName, bool] = {}
	for number: int in range(1, 121):
		var is_new: bool = false
		for trick: StringName in _get_names(book, number).slice(0, TrickBook.PLAYED):
			is_new = is_new or not met.has(trick)
			met[trick] = true
		if SpecialMission.uses_book(number):
			assert_true(is_new, "level %d has something nobody has seen" % number)


func test_no_trick_comes_back_too_soon() -> void:
	for run_seed: int in PLAYERS:
		var book: TrickBook = _create_book(run_seed)
		var last_seen: Dictionary[StringName, int] = {}
		var rests: Array[int] = []
		for number: int in range(1, 101):
			var early: Array[StringName] = _get_names(book, number).slice(0, TrickBook.PLAYED)
			var unique: Dictionary[StringName, bool] = {}
			for trick: StringName in early:
				unique[trick] = true
				if last_seen.has(trick) and number > 20:
					rests.append(number - last_seen[trick])
				last_seen[trick] = number
			assert_eq(unique.size(), early.size(), "nothing twice in level %d" % number)
		rests.sort()
		@warning_ignore("integer_division")
		assert_gt(rests[rests.size() / 2], 8, "usually it stays away for many levels")
		assert_gt(rests[0], 2, "and never comes back at once")


func test_plan_does_not_depend_on_the_order_of_questions() -> void:
	var book: TrickBook = _create_book(9)
	var straight: Array[StringName] = _get_names(book, 34)
	book.deal(60)
	assert_eq(_get_names(book, 34), straight, "going back")
	assert_eq(_get_names(_create_book(9), 34), straight, "starting there")
	assert_ne(_get_names(_create_book(10), 34), straight, "everybody has a plan of their own")


func test_plans_exist_for_every_level_there_will_ever_be() -> void:
	var book: TrickBook = _create_book(3)
	for number: int in [999, 1000, 1001, 2_000_001, 2_000_000_001]:
		if SpecialMission.uses_book(number):
			assert_eq(book.deal(number).size(), TrickBook.HAND, "level %d" % number)


func test_a_deck_plays_all_its_tricks_before_it_begins_again() -> void:
	var tricks: Array[Passage] = PassageCatalog.create_all().slice(0, 6)
	var deck := SurpriseDeck.new(tricks)
	for round_number: int in 2:
		for trick: Passage in tricks:
			assert_eq(deck.draw(), trick)
	var other: SurpriseDeck = deck.copy()
	other.draw()
	assert_eq(deck.draw(), tricks[0], "a copy does not change the original")
