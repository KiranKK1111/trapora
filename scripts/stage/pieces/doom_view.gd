class_name DoomView
extends PieceView
## Shows what hunts the player: the crushing wheel of a factory engine, a few times as tall as the hero. A flywheel of
## cast iron with teeth of hardened steel around its rim. It rolls on the ground it crosses, sparks fly where its teeth
## strike, and behind it the light goes out.

const DARK := Color("0b0518")
## How far the darkness goes on behind it, and where it begins and is complete behind the front of the wheel.
const NIGHT: float = 4000.0
const NIGHT_BEGINS: float = 300.0
const NIGHT_FULL: float = 540.0
const DEFAULT_GROUND: float = 840.0
## The wheel is heavy: over a gap it drops with this, in pixels per second squared.
const GRAVITY: float = 1900.0
## Over a pit wider than itself it sinks this far, as a share of its radius, before the far edge lifts it out again.
const SINK: float = 0.6
const WHEEL_RADIUS: float = 150.0
## The rim, as shares of the radius: light from above lies on it however the wheel turns.
const RIM_INSIDE: float = 0.625
const RIM_OUTSIDE: float = 0.8
const RIM_PARTS: int = 48
const SPARKS: int = 7
const LIGHT := Color(1.0, 0.9, 0.8, 0.5)
const LIGHT_REACH: float = 380.0

## The height of the ground at every column of the level, or INF over a pit. Without it the ground is flat.
var floors := PackedFloat32Array()

## The height at which the lowest point of the wheel is.
var _ground: float = DEFAULT_GROUND
## The ground it stood on last with its whole weight.
var _firm: float = DEFAULT_GROUND
var _fall: float = 0.0
var _is_resting: bool = true
var _is_placed: bool = false
var _is_shining: bool = false


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _is_shining:
		WorldLight.set_beast(Vector2.ZERO, Color(1.0, 1.0, 1.0, 0.0), 1.0)


## In a mission full of laps it waits unseen, or it could be met before it wakes up.
func sync(delta: float) -> void:
	super(delta)
	_follow_ground(delta)
	var doom: DoomModel = model
	var is_shown: bool = doom.is_awake or model.spec.cells.position.x == 0
	modulate.a = 1.0 if is_shown else 0.0
	_shine(is_shown)


## The middle of the great wheel, in the level.
func get_wheel_center() -> Vector2:
	return model.rect.position + lunge + _get_wheel()


## A little light lies on the wheel, so that the eye can find it in the dusk.
func _shine(is_shown: bool) -> void:
	if is_shown:
		WorldLight.set_beast(get_wheel_center(), LIGHT, LIGHT_REACH)
	elif _is_shining:
		WorldLight.set_beast(Vector2.ZERO, Color(1.0, 1.0, 1.0, 0.0), 1.0)
	_is_shining = is_shown


## The wheel rolls on whatever is below it, as a wheel does: it rests on the highest thing under its rim, so it dips
## into a gap that is narrower than itself, rolls up over the corner of a step, and drops off an edge with its weight.
func _follow_ground(delta: float) -> void:
	if floors.is_empty():
		return
	var middle: float = model.rect.end.x - WHEEL_RADIUS * 0.97
	var rest: float = get_rest(floors, middle, WHEEL_RADIUS)
	var under: int = clampi(floori(middle / Playfield.CELL), 0, floors.size() - 1)
	if is_finite(floors[under]):
		_firm = floors[under]
	elif not _is_placed:
		_firm = rest if is_finite(rest) else DEFAULT_GROUND
	var target: float = minf(rest, _firm + WHEEL_RADIUS * SINK)
	if not _is_placed or target <= _ground:
		# The ground carries it, or lifts it over a corner.
		_ground = target
		_fall = 0.0
		_is_resting = true
	else:
		_fall += GRAVITY * delta
		_ground = minf(_ground + _fall * delta, target)
		_is_resting = _ground >= target
		if _is_resting:
			_fall = 0.0
	_is_placed = true


## Where the lowest point of a wheel is that rests on the ground: [param heights] has the height of the ground for
## every column, or INF over a pit. INF if nothing is below the wheel at all.
static func get_rest(heights: PackedFloat32Array, middle: float, radius: float) -> float:
	var rest: float = INF
	var first: int = maxi(floori((middle - radius) / Playfield.CELL), 0)
	var last: int = mini(floori((middle + radius) / Playfield.CELL), heights.size() - 1)
	for column: int in range(first, last + 1):
		if is_finite(heights[column]):
			# How far the nearest point of this piece of ground is from the middle of the wheel, sideways.
			var away: float = maxf(maxf(column * Playfield.CELL - middle, middle - (column + 1) * Playfield.CELL), 0.0)
			if away < radius:
				rest = minf(rest, heights[column] - sqrt(radius * radius - away * away) + radius)
	return rest


func _get_wheel() -> Vector2:
	return Vector2(DoomModel.DEPTH - WHEEL_RADIUS * 0.97, _ground - WHEEL_RADIUS + sin(_time * 13.0) * 1.5)


func _draw() -> void:
	_draw_night(DoomModel.DEPTH - NIGHT_FULL, DoomModel.DEPTH - NIGHT_BEGINS)
	var center: Vector2 = _get_wheel()
	if _is_resting:
		Sculpture.draw_shadow(self, Vector2(center.x, _ground), WHEEL_RADIUS * 0.8)
	if _is_resting:
		_draw_sparks(Vector2(center.x + 14.0, _ground - 3.0))
	Sculpture.draw(self, &"engine_wheel", 0, Transform2D(((model as DoomModel).edge + lunge.x) / WHEEL_RADIUS, center), WHEEL_RADIUS)
	# The light falls from above, however the wheel turns.
	var batch := PolygonBatch.new()
	batch.transform = Transform2D(0.0, center)
	for index: int in RIM_PARTS:
		var from := Vector2.from_angle(TAU * index / RIM_PARTS)
		var to := Vector2.from_angle(TAU * (index + 1) / RIM_PARTS)
		var light: float = from.dot(Vector2(0.55, -0.835))
		var shade: Color = Color(1.0, 0.96, 0.9, 0.2 * light) if light > 0.0 else Color(0.02, 0.01, 0.05, -0.42 * light)
		batch.add(PackedVector2Array([from * WHEEL_RADIUS * RIM_INSIDE, from * WHEEL_RADIUS * RIM_OUTSIDE, to * WHEEL_RADIUS * RIM_OUTSIDE, to * WHEEL_RADIUS * RIM_INSIDE]), shade)
	batch.draw_on(self)


## Steel on stone: sparks fly back from where the teeth strike the ground, and fall.
func _draw_sparks(from: Vector2) -> void:
	if not (model as DoomModel).is_awake:
		return
	for index: int in SPARKS:
		var age: float = fposmod(_time * (1.7 + 0.23 * index) + index * 0.37, 1.0)
		var seed_: float = floorf(_time * (1.7 + 0.23 * index) + index * 0.37) * 7.31 + index * 3.7
		var speed := Vector2(-150.0 - 170.0 * absf(sin(seed_)), -90.0 - 190.0 * absf(sin(seed_ * 1.7)))
		var at: Vector2 = from + speed * age * 0.5 + Vector2(0.0, 330.0 * age * age * 0.5)
		var way: Vector2 = (speed + Vector2(0.0, 330.0 * age)).normalized()
		draw_line(at, at - way * 9.0 * (1.0 - age), Color(WorldLight.EMBER_CORE, 1.0 - age), 2.0, true)


## Draws the darkness that follows it: the light goes out between the two places.
func _draw_night(from: float, to: float) -> void:
	var clear := Color(DARK, 0.0)
	draw_polygon(PackedVector2Array([Vector2(-NIGHT, -400.0), Vector2(from, -400.0), Vector2(from, 1500.0), Vector2(-NIGHT, 1500.0)]), PackedColorArray([DARK, DARK, DARK, DARK]))
	draw_polygon(PackedVector2Array([Vector2(from, -400.0), Vector2(to, -400.0), Vector2(to, 1500.0), Vector2(from, 1500.0)]), PackedColorArray([DARK, clear, clear, DARK]))
