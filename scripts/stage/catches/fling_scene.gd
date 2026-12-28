class_name FlingScene
extends CatchScene
## A hit that knocks the hero down. The body is thrown back, falls with its own weight, and stays where it lands. In
## the water it drifts away without will.

const HOLD: float = 0.07
const SOOT := Color(0.07, 0.05, 0.06)
const THROW := Vector2(190.0, -330.0)
const GRAVITY: float = 1700.0
## The middle of a lying body is this far above the ground.
const LYING: float = 9.0
## Further down than this there is no ground worth waiting for.
const DEEP: float = 700.0

## Fire and steam leave their marks.
var _is_scorched: bool
var _way: float
var _speed := Vector2.ZERO
var _landed_at: float = -1.0
var _has_ground: bool


func _init(is_scorched: bool = false) -> void:
	_is_scorched = is_scorched


func _begin() -> void:
	length = 1.25 if prey.in_water else 1.1
	prey.layer = FRONT + 1
	_way = _get_side()
	_speed = Vector2(_way * THROW.x, THROW.y)
	_has_ground = prey.floor_y - _start.y < DEEP


func _act(delta: float) -> void:
	var age: float = maxf(time - HOLD, 0.0)
	if age == 0.0:
		# The moment of the hit: the body stiffens.
		prey.at = _start + Vector2(sin(time * 160.0) * 2.0, 0.0)
	elif prey.in_water:
		prey.at = _start + Vector2(_way * 110.0 * (1.0 - exp(-age * 3.0)), -26.0 * (1.0 - exp(-age * 5.0)) + 40.0 * age * age)
		prey.turn = _way * 1.9 * (1.0 - exp(-age * 1.6))
	elif _landed_at < 0.0:
		_speed.y += GRAVITY * delta
		prey.at += _speed * delta
		# Falling backwards, the body turns until it lies.
		prey.turn = move_toward(prey.turn, _way * PI * 0.5, 5.2 * delta)
		if _has_ground and prey.at.y >= prey.floor_y - LYING:
			prey.at.y = prey.floor_y - LYING
			_landed_at = time
			_say(&"thud", time)
	else:
		# It slides a little, and then it is still.
		_speed.x *= exp(-9.0 * delta)
		prey.at.x += _speed.x * delta
		prey.turn = lerp_angle(prey.turn, _way * PI * 0.5, 1.0 - exp(-18.0 * delta))
	prey.struggle = 1.0 - _part(HOLD, 0.3)
	prey.alpha = 1.0 - _part(length - 0.2, length)
	var flash: float = 1.0 - _part(0.0, 0.12)
	prey.color = Color(SOOT, 0.82 * _part(0.0, 0.1)) if _is_scorched and flash <= 0.4 else Color(1.0, 0.96, 0.9, 0.5 * flash)
	_say(&"lost", 0.0)


func _draw() -> void:
	if prey.in_water:
		_draw_air(prey.at, HOLD)
		return
	if _is_scorched:
		_draw_cloud(_start, 0.0, 14, Vector2(90.0, 70.0), 34.0, Color(0.16, 0.13, 0.14, 0.7))
	if _landed_at >= 0.0:
		# Dust where the body came down.
		_draw_cloud(Vector2(prey.at.x, prey.floor_y - 4.0), _landed_at, 9, Vector2(70.0, 16.0), 15.0, Color(0.8, 0.76, 0.7, 0.4))
