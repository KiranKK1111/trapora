class_name TrickBook
extends RefCounted
## Plans which tricks a player meets, level by level, so that there is always something new and nothing comes back too soon.
##
## It starts with a few tricks and never stops adding more: first the written ones, then grown versions of those the player
## knows well, and mixtures of two. It remembers when each was played and prefers those that have rested longest.

## Tricks of the very first level, and how many each of the next levels brings.
const FIRST_TRICKS: int = 14
const EARLY_LEVELS: int = 10
const EARLY_RATE: int = 2
## A trick grows up after it was played this often.
const KNOWN_AFTER: int = 3
const GROWS_FROM: int = 6
const GROWN_PER_LEVEL: int = 2
## From this level on, every level adds a mixture of two tricks, which makes five for every set of levels.
const MIXES_FROM: int = 11
## A level gets this many tricks to choose from, in order. About so many of them are really played.
const HAND: int = 24
const PLAYED: int = 13
## Up to so many levels may be added to or taken from the rest of a trick, or the same ones would always come together.
const JITTER: int = 3
## The plans of so many levels are kept, because the ones around the current level are asked for again.
const KEPT: int = 12
## Nobody can wait until the plan of a million levels is made, so it begins anew after this many.
const ERA: int = 1000

class Entry:
	extends RefCounted
	var passage: Passage
	## The level that played it last, or 0.
	var last: int = 0
	var times: int = 0
	## A grown trick or a mixture does not grow any more.
	var is_basic: bool = true
	var has_grown: bool = false
	var order: int = 0

var _run_seed: int
## The written tricks in the order in which this player meets them.
var _waiting: Array[Passage] = []
var _open: Array[Entry] = []
var _mixes: Array[Passage] = []
var _mixed: int = 0
## The last level that was planned.
var _level: int = 0
var _hands: Dictionary[int, Array] = {}
var _counts: Dictionary[int, int] = {}
var _tricks: Array[Passage] = []


func _init(run_seed: int, tricks: Array[Passage]) -> void:
	_run_seed = run_seed
	_tricks = tricks


## The tricks for a level, in the order in which they should be played. Empty for levels that bring their own.
func deal(number: int) -> Array[Passage]:
	_plan(number)
	var hand: Array[Passage] = []
	hand.assign(_hands[number])
	return hand


## How many kinds of tricks a player can have met by the end of a level.
func get_kind_count(number: int) -> int:
	_plan(number)
	return _counts[number]


func _plan(number: int) -> void:
	if _hands.has(number):
		return
	@warning_ignore("integer_division")
	var era: int = (number - 1) / ERA * ERA
	if _level == 0 or number <= _level or _level < era:
		_begin(era)
	while _level < number:
		_level += 1
		_add_level(_level, era)
		_hands.erase(_level - KEPT)
		_counts.erase(_level - KEPT)


func _begin(era: int) -> void:
	_level = era
	_mixed = 0
	_open.clear()
	_hands.clear()
	_counts.clear()
	var random := SeededRandom.new(SeededRandom.combine(_run_seed, 77))
	_waiting = _shuffle(_tricks, random)
	# The gentle ones come first. The order among equals is different for every player.
	var places: Dictionary[Passage, int] = {}
	for index: int in _waiting.size():
		places[_waiting[index]] = _waiting[index].first_level * 1000 + index
	_waiting.sort_custom(func(first: Passage, second: Passage) -> bool: return places[first] < places[second])
	_mixes = _create_mixes(random)


## Every possible pair, the plain ones first.
func _create_mixes(random: SeededRandom) -> Array[Passage]:
	var plain: Array[Passage] = []
	var grown: Array[Passage] = []
	for passage: Passage in _waiting:
		for air: int in DuoPassage.TOTAL:
			if DuoPassage.is_possible(passage, air as DuoPassage.Air):
				plain.append(DuoPassage.new(passage, air as DuoPassage.Air))
				grown.append(DuoPassage.new(GrownPassage.new(passage), air as DuoPassage.Air))
	return _shuffle(plain, random) + _shuffle(grown, random)


func _add_level(number: int, era: int) -> void:
	if not SpecialMission.uses_book(number):
		# It brings its own tricks. What it leaves out comes with the next level.
		_hands[number] = []
		_counts[number] = _open.size()
		return
	var random := SeededRandom.new(SeededRandom.combine(_run_seed, 7000 + number))
	var fresh: Array[Entry] = []
	var is_new_era: bool = number == era + 1 and era > 0
	var wanted: int = _tricks.size() if era > 0 else FIRST_TRICKS + EARLY_RATE * mini(number - 1, EARLY_LEVELS - 1) + maxi(number - EARLY_LEVELS, 0)
	while not _waiting.is_empty() and _open.size() + fresh.size() - _count_later() < wanted:
		fresh.append(_create_entry(_waiting.pop_front() as Passage, true))
	if number >= GROWS_FROM:
		for index: int in GROWN_PER_LEVEL:
			var grown: Entry = _grow_one()
			if grown != null:
				fresh.append(grown)
	while number - era - MIXES_FROM >= _mixed and not _mixes.is_empty():
		_mixed += 1
		fresh.append(_create_entry(_mixes.pop_front() as Passage, false))
	if is_new_era:
		# There is nothing new any more, only a new order.
		_open.append_array(fresh)
		fresh.clear()
	_deal_hand(number, fresh, random)
	_open.append_array(fresh)
	_counts[number] = _open.size()


## Those that are not written ones.
func _count_later() -> int:
	return _open.reduce(func(count: int, entry: Entry) -> int: return count + int(not entry.is_basic), 0)


func _create_entry(passage: Passage, is_basic: bool) -> Entry:
	var entry := Entry.new()
	entry.passage = passage
	entry.is_basic = is_basic
	return entry


func _grow_one() -> Entry:
	for entry: Entry in _open:
		if entry.is_basic and not entry.has_grown and entry.times >= KNOWN_AFTER:
			entry.has_grown = true
			return _create_entry(GrownPassage.new(entry.passage), false)
	return null


## New tricks are always among the first, so that every level really has them. The others are those that rested longest.
func _deal_hand(number: int, fresh: Array[Entry], random: SeededRandom) -> void:
	for index: int in _open.size():
		var entry: Entry = _open[index]
		# One key per trick keeps the order the same on every device.
		entry.order = (entry.last + random.between(0, JITTER)) * 10000 + index
	var rested: Array[Entry] = _open.duplicate()
	rested.sort_custom(func(first: Entry, second: Entry) -> bool: return first.order < second.order)
	var early: Array[Entry] = fresh.slice(0, PLAYED)
	early.append_array(rested.slice(0, PLAYED - early.size()))
	var hand: Array[Passage] = []
	while not early.is_empty():
		var entry: Entry = early.pop_at(random.between(0, early.size() - 1))
		entry.last = number
		entry.times += 1
		hand.append(entry.passage)
	for entry: Entry in fresh.slice(PLAYED) + rested:
		if hand.size() < HAND and not hand.has(entry.passage):
			hand.append(entry.passage)
	_hands[number] = hand


static func _shuffle(passages: Array[Passage], random: SeededRandom) -> Array[Passage]:
	var left: Array[Passage] = passages.duplicate()
	var shuffled: Array[Passage] = []
	while not left.is_empty():
		var at: int = random.between(0, left.size() - 1)
		shuffled.append(left[at])
		# Taking from the middle would be slow for hundreds of them.
		left[at] = left.back()
		left.pop_back()
	return shuffled
