class_name CrusherHallPassage
extends Passage
## Sleeping stone faces. Not all of them are asleep.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	var restless: int = random.between(0, 2)
	for index: int in random.between(3, 3 + difficulty / 50):
		var trigger: StringName = PieceTrigger.NEAR if index == restless or random.chance(45) else PieceTrigger.NEVER
		var other: StringName = PieceTrigger.NEVER if trigger == PieceTrigger.NEAR and random.chance(60) else PieceTrigger.NEAR
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			# Some stop above the player's head and only say boo.
			var joke: int = 2 if random.chance(30) else 0
			to.piece(PieceTypes.CRUSHER, Rect2i(to.column, to.row - 6, 2, 2), Vector2i(0, 4), joke, 0,
					trigger if turn == PieceSpec.Round.FIRST else other, random.between(5, 60))
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer_line(to.column, to.row - 1, 2)
		to.ground(random.between(5, 6))
	to.ground(1)
