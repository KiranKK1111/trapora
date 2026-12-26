class_name PrankLiftPassage
extends Passage
## The ground is a lift. Up or down is a matter of luck.


func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"going_up", &"going_down")
	to.ground(4)
	for index: int in 2:
		var goes_up: bool = index == 1
		to.twisted_ground(3, Vector2i(0, -5) if goes_up else Vector2i(0, 12), PieceTrigger.STEP if goes_up else PieceTrigger.NEVER, 0,
				PieceTrigger.STEP, 0, Vector2i(0, -5) if goes_up else Vector2i(0, 12))
	to.glimmer_line(to.column - 3, to.row - 6, 3)
	to.wall(random.between(5, 7), 5)
	to.ground(4)
