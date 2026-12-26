class_name GuardedFerryPassage
extends Passage
## A ride with a post in the way, so the passenger has to jump.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"platform", 6, 7)


func build(to: LapBuilder, _random: SeededRandom, difficulty: int) -> void:
	var reach: int = 8
	to.piece(PieceTypes.MOVER, Rect2i(to.column + 1, to.row, 3, 1), Vector2i(reach, 0), 68 - difficulty / 8, 0)
	# A post in the middle forces a jump during the ride.
	to.ledge(to.column + 7, to.row - 1, 1)
	if difficulty > 55:
		to.lap.spikes.append(Rect2i(to.column + 7, to.row - 2, 1, 1))
	to.glimmer_line(to.column + 6, to.row - 5, 3)
	to.gap(reach + 5)
	to.ground(4)
