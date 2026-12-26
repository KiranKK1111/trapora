class_name SeaBuilder
extends RefCounted
## Lays out stretches of water to swim through: a shore, a dive, some sections with one danger each, and a way out.

enum Section { GARDEN, GATES, EELS, PUFFERS, HUNT, CLAMS, CURRENT, TRENCH }

const SECTIONS: int = 8
## Row of the ground beside the water. Its surface is just below.
const SHORE_ROW: int = 7
## Height of the steps that lead up to the shore and down again.
const STEP: int = 2
## Rows by which a trail of glimmers goes up and down.
const WAVE: Array[int] = [0, 1, 1, 0, -1, -1]

@warning_ignore_start("integer_division")

var _to: LapBuilder
var _random: SeededRandom
var _difficulty: int
## The highest row of the water, where rocks hang from.
var _top: int
## Rocks in the open sea rise above the surface by this much.
var _rock_top: int
var _deck: Array[int] = []


func _init(to: LapBuilder, random: SeededRandom, difficulty: int, top: int = SHORE_ROW, rock_top: int = SHORE_ROW - 1) -> void:
	_to = to
	_random = random
	_difficulty = difficulty
	_top = top
	_rock_top = rock_top


## A whole sea between two shores, at least [param length] columns wide. Starts and ends on dry ground.
func build_sea(length: int) -> void:
	while _to.row > SHORE_ROW:
		_to.rise_to(maxi(_to.row - STEP, SHORE_ROW))
		_to.ground(_random.between(2, 3))
	_to.ground(2)
	var start: int = _to.column
	_to.rise_to(Playfield.FLOOR_ROW)
	_to.glimmer_line(start, SHORE_ROW + 1, 1)
	_to.ground(3)
	while _to.column - start < length:
		add_section()
	_to.ground(3)
	_to.lap.waters.append(Rect2i(start, SHORE_ROW, _to.column - start, Playfield.ROWS - SHORE_ROW))
	_to.rise_to(SHORE_ROW)
	_to.ground(4)
	while _to.row < Playfield.FLOOR_ROW - 3:
		_to.rise_to(_to.row + 3)
		_to.ground(3)


## Every kind comes once before one comes again.
func add_section() -> void:
	if _deck.is_empty():
		_deck.assign(range(SECTIONS))
	var section: int = _deck.pop_at(_random.between(0, _deck.size() - 1))
	match section:
		Section.GARDEN:
			_add_garden()
		Section.GATES:
			_add_gates()
		Section.EELS:
			_add_eels()
		Section.PUFFERS:
			_add_puffers()
		Section.HUNT:
			_add_hunt()
		Section.CLAMS:
			_add_clams()
		Section.CURRENT:
			_add_current()
		Section.TRENCH:
			_add_trench()
	_to.ground(2)


## Jellyfish going up and down, with glimmers in a wave between them.
func _add_garden() -> void:
	for index: int in _random.between(2, 3 + _difficulty / 60):
		_add_wave(5)
		_add_jelly(_to.column + 3, _random.between(0, 99))
		_to.ground(5)


## Rocks from below and from above, in turns.
func _add_gates() -> void:
	var from_below: bool = _random.chance(50)
	for index: int in _random.between(3, 4):
		var opening: int = 3 if _random.chance(100 - _difficulty) else 2
		if from_below:
			var top: int = _top + 1 + opening
			_to.block(Rect2i(_to.column, top, 2, Playfield.FLOOR_ROW - top))
			if _difficulty > 25:
				_to.lap.spikes.append(Rect2i(_to.column, top - 1, 1 if opening == 2 else 2, 1))
			_to.glimmer(_to.column + 1, _top + 1)
		else:
			_to.block(Rect2i(_to.column, _rock_top, 2, Playfield.FLOOR_ROW - opening - _rock_top))
			_to.glimmer(_to.column + 1, Playfield.FLOOR_ROW - 1)
		_to.ground(2)
		from_below = not from_below
		_to.ground(_random.between(4, 5))


## Eels in dens on the bottom. They wait somewhere else for those who know them.
func _add_eels() -> void:
	for index: int in _random.between(2, 3):
		_to.round = PieceSpec.Round.FIRST
		_to.piece(PieceTypes.EEL, Rect2i(_to.column + 1, Playfield.FLOOR_ROW - 1, 1, 1), Vector2i(0, -_random.between(4, 5)))
		_to.round = PieceSpec.Round.AGAIN
		_to.piece(PieceTypes.EEL, Rect2i(_to.column + 3, Playfield.FLOOR_ROW - 1, 1, 1), Vector2i(0, -_random.between(4, 5)))
		_to.round = PieceSpec.Round.ALWAYS
		_to.glimmer_line(_to.column + 1, Playfield.FLOOR_ROW - 3, 3)
		_to.ground(6)


func _add_puffers() -> void:
	for index: int in _random.between(2, 3):
		var row: int = _random.between(_top + 1, Playfield.FLOOR_ROW - 2)
		_to.piece(PieceTypes.PUFFER, Rect2i(_to.column + 1, row, 4, 1), Vector2i.ZERO, _random.between(40, 64), _random.between(0, 99))
		_to.glimmer_line(_to.column + 2, row, 2)
		_to.ground(7)


## A shark. It comes from the front, and for those who expect that, from behind.
func _add_hunt() -> void:
	var length: int = _random.between(15, 19)
	var lane := Rect2i(_to.column, _top + 1, length, Playfield.FLOOR_ROW - _top - 1)
	_to.round = PieceSpec.Round.FIRST
	_to.piece(PieceTypes.HUNTER, lane, Vector2i(-1, 0), 0, 0, &"", 120)
	_to.round = PieceSpec.Round.AGAIN
	_to.piece(PieceTypes.HUNTER, lane, Vector2i(1, 0), 0, 0, &"", 200)
	_to.round = PieceSpec.Round.ALWAYS
	var end: int = _to.column + length
	while _to.column < end - 5:
		_add_wave(4)
		_to.ground(4)
		# Something to hide behind, or so it seems.
		_to.block(Rect2i(_to.column, Playfield.FLOOR_ROW - 1, 2, 1))
		_to.ground(2)
	_to.ground(maxi(end - _to.column, 1))


## Pearls in open shells, and jellyfish above that make the bottom look safe.
func _add_clams() -> void:
	for index: int in _random.between(2, 3):
		_to.piece(PieceTypes.CLAM, Rect2i(_to.column + 1, Playfield.FLOOR_ROW - 1, 2, 1))
		_to.piece(PieceTypes.JELLY, Rect2i(_to.column + 4, _top + 1, 1, 4), Vector2i.ZERO, _random.between(34, 48), _random.between(0, 99))
		_to.glimmer_line(_to.column + 3, Playfield.FLOOR_ROW - 1, 2)
		_to.ground(6)


## A tunnel in which the water pushes down onto thorns, or back.
func _add_current() -> void:
	var length: int = _random.between(6, 8 + _difficulty / 50)
	_to.ground(2)
	_to.block(Rect2i(_to.column, _rock_top, length, 3 + _top - _rock_top))
	var is_down: bool = _random.chance(60)
	_to.piece(PieceTypes.DRAFT, Rect2i(_to.column, _top + 3, length, Playfield.FLOOR_ROW - _top - 3), Vector2i(0, 1) if is_down else Vector2i(-1, 0),
			7 + _difficulty / 30, 0, DraftModel.WIND)
	_to.thorns(_to.column + 1, length - 2)
	_to.glimmer_line(_to.column + 1, Playfield.FLOOR_ROW - 3, length - 2)
	_to.ground(length + 2)


## The bottom drops away, and the deep pulls.
func _add_trench() -> void:
	var length: int = _random.between(5, 7)
	_to.piece(PieceTypes.DRAFT, Rect2i(_to.column, _top + 3, length, Playfield.ROWS - _top - 3), Vector2i(0, 1), 9 + _difficulty / 30, 0, DraftModel.WIND)
	_add_jelly(_to.column + length / 2, _random.between(0, 99))
	_add_wave(length)
	_to.gap(length)


func _add_jelly(column: int, phase: int) -> void:
	_to.piece(PieceTypes.JELLY, Rect2i(column, _top + 1, 1, Playfield.FLOOR_ROW - _top - 1), Vector2i.ZERO,
			_random.between(46, 62) - _difficulty / 10, phase)


func _add_wave(length: int) -> void:
	var middle: int = (_top + Playfield.FLOOR_ROW) / 2
	for index: int in length:
		_to.glimmer(_to.column + index, middle + WAVE[index % WAVE.size()])
