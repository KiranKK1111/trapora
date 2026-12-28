class_name Wisp
extends Node2D
## The light the hero carries: a small flame of its own will that floats behind the shoulder. It is the lantern of
## [WorldLight], so everything near it shows its colours. It moves on its own, a little late, which makes the hero's
## movements easier to read.

const SHOULDER := Vector2(-30.0, -96.0)
const PULL: float = 60.0
const CALM: float = 9.0
const BOB: float = 5.0
const DIM: float = 0.3
const DIM_REACH: float = 0.55
## How quickly the light answers when it goes out or comes back.
const CHANGE: float = 3.2
const FLARE_TIME: float = 0.5
const WARM := Color(1.0, 0.86, 0.6)
const MOTES: int = 6

## Where the wisp wants to be: the feet of whom it follows, and the way they face.
var feet := Vector2.ZERO
var facing: float = 1.0
## Out when the hero is lost. It never goes out completely, so the place stays visible.
var is_lit: bool = true
## One small light circles the wisp for every hit the hero can take.
var power: int = 0
## Brighter and larger during a star rush.
var is_blazing: bool = false
## The colour of the flame. Great powers change it.
var tint := WARM

var _speed := Vector2.ZERO
var _time: float = 0.0
var _light: float = 1.0
var _flare: float = 0.0
var _halo: Sprite2D = SoftGlow.create(Vector2.ZERO, 560.0, WARM, 0.1)
var _glow: Sprite2D = SoftGlow.create(Vector2.ZERO, 120.0, WARM, 0.5)
var _core: Sprite2D = SoftGlow.create(Vector2.ZERO, 26.0, Color(1.0, 0.97, 0.88), 1.0)
var _motes: Array[Sprite2D] = []
var _blaze: float = 0.0


func _init() -> void:
	top_level = true
	z_index = 2
	# It moves every drawn frame, not every step of the rules.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for part: Sprite2D in [_halo, _glow, _core]:
		part.show_behind_parent = false
		add_child(part)
	for index: int in MOTES:
		var mote: Sprite2D = SoftGlow.create(Vector2.ZERO, 15.0, Color(1.0, 0.95, 0.8), 0.95)
		mote.show_behind_parent = false
		mote.hide()
		_motes.append(mote)
		add_child(mote)


## Puts the wisp where it belongs at once, after a new start.
func settle() -> void:
	position = _get_place()
	_speed = Vector2.ZERO
	_flare = FLARE_TIME
	_shine()


func _process(delta: float) -> void:
	_time += delta
	_speed += (_get_place() - position) * PULL * delta
	_speed *= exp(-CALM * delta)
	position += _speed * delta
	_light = move_toward(_light, 1.0 if is_lit else DIM, CHANGE * delta)
	_flare = maxf(_flare - delta, 0.0)
	_blaze = move_toward(_blaze, 1.0 if is_blazing else 0.0, CHANGE * delta)
	_shine()


func _get_place() -> Vector2:
	return feet + Vector2(SHOULDER.x * facing, SHOULDER.y) + Vector2(sin(_time * 1.3) * BOB, sin(_time * 2.1) * BOB)


func _shine() -> void:
	var flicker: float = 0.95 + 0.05 * sin(_time * 11.0) * sin(_time * 4.3)
	var flare: float = maxf(_flare / FLARE_TIME, _blaze * 0.6)
	var strength: float = _light * flicker
	_halo.modulate = Color(tint, 0.1 * strength + 0.25 * flare)
	_glow.modulate = Color(tint, 0.5 * strength + 0.4 * flare)
	_core.scale = Vector2.ONE * (26.0 + 30.0 * flare) / SoftGlow.DOT.get_width() * (0.6 + 0.4 * _light)
	for index: int in MOTES:
		var mote: Sprite2D = _motes[index]
		mote.visible = index < power and is_lit
		if mote.visible:
			var turn: float = _time * 2.1 + TAU * index / power
			mote.position = Vector2(cos(turn) * 25.0, sin(turn) * 14.0 + 3.0 * sin(_time * 3.0 + index))
			mote.modulate = Color(tint.lerp(Color.WHITE, 0.5), 0.95)
	WorldLight.move_lantern(position)
	WorldLight.set_lantern(strength, WorldLight.REACH * lerpf(DIM_REACH, 1.0, _light) * (1.0 + 0.3 * flare))
