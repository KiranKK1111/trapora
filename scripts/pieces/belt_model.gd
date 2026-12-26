class_name BeltModel
extends PieceModel
## Ground that moves by itself. A belt carries the player along, ice does not let go of them.

const ICE := &"ice"
const TURNS := &"turns" ## Runs the other way as soon as the player has passed the middle.
const SPEED: float = 10.0
## How much of the player's pace the ice keeps, and how fast it takes and gives it.
const GLIDE: float = 0.55
const GRIP: float = 420.0

## Speed of the surface in pixels per second.
var pace: float
var has_turned: bool


## travel.x is the direction, and the period the speed in steps of [constant SPEED].
func reset() -> void:
	has_turned = false
	pace = 0.0 if spec.variant == ICE else spec.travel.x * spec.period * SPEED
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	if spec.variant == ICE:
		var goal: float = player.velocity.x * GLIDE if player.is_standing_on(rect) else 0.0
		pace = move_toward(pace, goal, GRIP * delta)
	elif spec.variant == TURNS and not has_turned and player.is_standing_on(rect) and (player.feet.x - rect.get_center().x) * spec.travel.x > 0.0:
		has_turned = true
		pace = -pace
		event = &"belt_turn"


func copy_state(from: PieceModel) -> void:
	pace = (from as BeltModel).pace
	has_turned = (from as BeltModel).has_turned


func is_solid() -> bool:
	return true


func get_carry() -> float:
	return pace


func get_state_key() -> int:
	return int(pace / 60.0) + 50 * int(has_turned)
