class_name PrankPassage
extends Passage
## An easy walk during which the game itself plays a joke, for example by turning the picture upside down.

const LENGTH: int = 13

var _first: StringName
var _again: StringName
var _sign: StringName
var _other_sign: StringName


func _init(p_first: StringName, p_again: StringName, p_sign: StringName, p_other_sign: StringName, p_first_level: int) -> void:
	super(&"trick", p_first_level, 9)
	_first = p_first
	_again = p_again
	_sign = p_sign
	_other_sign = p_other_sign


func get_id() -> StringName:
	return StringName("PrankPassage_%s" % _first)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.sign_twice(to.column, _sign, _other_sign)
	to.ground(3)
	for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
		to.round = turn
		to.piece(PieceTypes.PRANK, Rect2i(to.column, 2, LENGTH, to.row - 2), Vector2i.ZERO, 0, 0, _first if turn == PieceSpec.Round.FIRST else _again)
	to.round = PieceSpec.Round.ALWAYS
	to.ground(4)
	to.glimmer_line(to.column, to.row - 1, 3)
	to.ground(3)
	var step: int = to.climb(random.between(1, 2))
	to.glimmer_line(to.column, to.row - 1, 3)
	to.ground(3)
	to.climb(-step)
	to.ground(4)
