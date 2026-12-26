@abstract
class_name RulerModel
extends PieceModel
## The ruler of an arena. Jumping on its head hurts it, but only at certain moments. Three hits, and it gives up.

const MAX_HEALTH: int = 3
const STOMP_DEPTH: float = 34.0
const STOMP_SPEED: float = 900.0
const KICK: float = 560.0
const HURT_TIME: float = 1.0
const FAREWELL_TIME: float = 1.8

var health: int
## Seconds in the current state.
var time: float
## Which way it looks: -1 or 1.
var facing: float
var _arena: Rect2


## Whether it can be hurt right now. Then it is harmless too.
@abstract func is_open() -> bool


## Whether it cannot be touched at all, for example because it is not there yet.
@abstract func is_away() -> bool


@abstract func is_beaten() -> bool


## Goes on after a hit. [member health] is already lower.
@abstract func _suffer() -> void


func _begin() -> void:
	health = MAX_HEALTH
	time = 0.0
	facing = -1.0
	_arena = Playfield.to_pixels(spec.cells)


## It gets faster with every hit. The period is its pace in percent.
func _get_pace() -> float:
	return spec.period * 0.01 + 0.1 * (MAX_HEALTH - health)


func _say_farewell(delta: float) -> void:
	if time >= FAREWELL_TIME and time - delta < FAREWELL_TIME:
		event = &"rift_won"


func overlaps(player: Rect2) -> bool:
	return not is_away() and rect.grow_individual(-14.0, -14.0 if not is_open() else 0.0, -14.0, 0.0).intersects(player)


func touch(player: PlayerProbe) -> Contact:
	if not is_open():
		return Contact.KILL
	if player.velocity.y <= 0.0 or player.feet.y > rect.position.y + STOMP_DEPTH:
		return Contact.NONE
	health -= 1
	event = &"boss_down" if health == 0 else &"boss_hurt"
	_suffer()
	return Contact.BOUNCE


func get_bounce_speed() -> float:
	return STOMP_SPEED


## Towards the wider side of the arena, so that nobody lands on it again.
func get_kick() -> float:
	return KICK if rect.get_center().x < _arena.get_center().x else -KICK


func _keep_inside(x: float) -> float:
	return clampf(x, _arena.position.x + rect.size.x * 0.5, _arena.end.x - rect.size.x * 0.5)
