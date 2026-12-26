class_name PrankModel
extends PieceModel
## A place where the game itself plays a joke, for example by turning the picture upside down.
##
## It never changes the rules: the joke lasts only while the player is in the area, where nothing can go wrong.

const CARD := &"card"
const FLIP := &"flip"
const DARK := &"dark"
const TINY := &"tiny"
const GIANT := &"giant"
const SCORE := &"score"
## Less dark than the others, so tricks may happen in it.
const DUSK := &"dusk"
const OVER := &"prank_over"

var is_running: bool
var is_done: bool


func reset() -> void:
	is_running = false
	is_done = false
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, _delta: float) -> void:
	var is_inside: bool = player.feet.x > rect.position.x and player.feet.x < rect.end.x
	if is_running and not is_inside:
		is_running = false
		event = OVER
	elif is_inside and not is_done:
		is_running = true
		is_done = true
		event = get_event(spec.variant)


func copy_state(from: PieceModel) -> void:
	is_running = (from as PrankModel).is_running
	is_done = (from as PrankModel).is_done


static func get_event(prank: StringName) -> StringName:
	return StringName("prank_" + prank)
