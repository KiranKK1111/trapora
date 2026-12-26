class_name TreeLayer
extends SceneryLayer
## A forest in the distance.

enum Kind {
	TREELINE, ## A distant row of rounded crowns.
	GROVE, ## Whole trees with visible crowns.
	TRUNKS, ## Huge near trunks that reach past the top of the screen.
}

@export var kind: Kind
## The colour of edges that face the moon, and of windows.
@export var light := Color("ffb776")


func _draw_scenery() -> void:
	match kind:
		Kind.TREELINE:
			_draw_treeline()
		Kind.GROVE:
			_draw_grove()
		Kind.TRUNKS:
			_draw_trunks()


func _draw_treeline() -> void:
	var x: float = 0.0
	while x < WIDTH:
		var radius: float = _rng.randf_range(70.0, 130.0)
		var center := Vector2(x, _rng.randf_range(640.0, 700.0) + 26.0 * sin(x * 0.004))
		_batch.add(OrganicShape.ellipse(center, Vector2(radius, radius * 0.86)), color)
		x += radius * 0.95
	_draw_gradient(PackedVector2Array([Vector2(0, 690), Vector2(WIDTH, 690), Vector2(WIDTH, GROUND_Y), Vector2(0, GROUND_Y)]), 690.0)


func _draw_grove() -> void:
	var x: float = 0.0
	while x < WIDTH:
		var crown := Vector2(x + _rng.randf_range(-20.0, 20.0), _rng.randf_range(400.0, 540.0))
		var width: float = _rng.randf_range(26.0, 40.0)
		_draw_gradient(OrganicShape.tapered(Vector2(x, GROUND_Y), Vector2(x + _rng.randf_range(-40.0, 40.0), 760.0), crown, width, width * 0.5), 560.0)
		for side: float in [-1.0, 1.0]:
			var fork: Vector2 = crown + Vector2(0.0, _rng.randf_range(60.0, 110.0))
			_draw_gradient(OrganicShape.tapered(fork, fork + Vector2(side * 30.0, -30.0), fork + Vector2(side * 85.0, -80.0), width * 0.4, 5.0), 560.0)
		for index: int in 9:
			var offset := Vector2.from_angle(TAU * index / 9.0) * Vector2(_rng.randf_range(70.0, 105.0), _rng.randf_range(38.0, 62.0))
			_batch.add(OrganicShape.ellipse(crown + offset, Vector2(_rng.randf_range(52.0, 78.0), _rng.randf_range(42.0, 60.0))), color)
		_batch.add(OrganicShape.ellipse(crown, Vector2(100.0, 62.0)), color)
		# Lighter leaves on the side of the moon give the crown a volume.
		for index: int in 7:
			var puff := Vector2(_rng.randf_range(-70.0, 95.0), _rng.randf_range(-70.0, 5.0))
			_batch.add(OrganicShape.ellipse(crown + puff, Vector2(_rng.randf_range(26.0, 46.0), _rng.randf_range(16.0, 28.0)), 0.0, 18), Color(light.lerp(color, 0.72), 0.55))
		x += _rng.randf_range(250.0, 400.0)


func _draw_trunks() -> void:
	var x: float = _rng.randf_range(100.0, 300.0)
	while x < WIDTH - 200.0:
		_draw_giant(x, _rng.randf_range(100.0, 230.0), _rng.randf_range(-45.0, 45.0))
		x += _rng.randf_range(560.0, 1050.0)


func _draw_giant(x: float, width: float, lean: float) -> void:
	for side: float in [-1.0, 1.0]:
		_draw_branch(Vector2(x, _rng.randf_range(90.0, 250.0)), side, width)
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in 41:
		var y: float = lerpf(ABOVE_SCREEN, GROUND_Y, index / 40.0)
		var center: float = x + lean * sin(y * 0.0021)
		var flare: float = pow(clampf((y - 560.0) / 360.0, 0.0, 1.0), 2.6) * width * 0.42
		var bark: float = sin(y * 0.021 + x) * 3.0
		left.append(Vector2(center - width * 0.45 - flare + bark, y))
		right.append(Vector2(center + width * 0.45 + flare + bark * 0.6, y))
	right.reverse()
	var lit: PackedVector2Array = right.duplicate()
	left.append_array(right)
	_draw_gradient(left, 420.0)
	_batch.add_polyline(lit, Color(light, 0.16), width * 0.09)
	_batch.add_polyline(lit, Color(light, 0.3), 4.0)
	_draw_bark(x, width, lean)
	if _rng.randf() < 0.75:
		_draw_home(Vector2(x + lean * 0.9, _rng.randf_range(430.0, 640.0)), width)
	_draw_shelves(x + lean * 0.6, width)


## Long wavy grooves.
func _draw_bark(x: float, width: float, lean: float) -> void:
	for groove: int in 5:
		var line := PackedVector2Array()
		var across: float = (groove - 2) * width * 0.16 + _rng.randf_range(-6.0, 6.0)
		var from: float = _rng.randf_range(-300.0, 250.0)
		for step: int in 13:
			var y: float = from + step * _rng.randf_range(42.0, 52.0)
			line.append(Vector2(x + lean * sin(y * 0.0021) + across + sin(y * 0.02 + groove * 2.0) * 7.0, y))
		_batch.add_polyline(line, Color(color.darkened(0.35), 0.5), 5.0)


## Somebody lives in there.
func _draw_home(at: Vector2, width: float) -> void:
	var half: float = width * 0.13
	for ring: int in 4:
		_batch.add(OrganicShape.ellipse(at, Vector2(half, half * 1.25) * (2.6 - ring * 0.42)), Color(light, 0.05 + ring * 0.03))
	_batch.add(OrganicShape.ellipse(at, Vector2(half * 1.28, half * 1.55)), color.darkened(0.3))
	_batch.add(OrganicShape.ellipse(at, Vector2(half, half * 1.25)), light)
	_batch.add_line(at - Vector2(0.0, half * 1.25), at + Vector2(0.0, half * 1.25), color.darkened(0.3), 5.0)
	_batch.add_line(at - Vector2(half, 0.0), at + Vector2(half, 0.0), color.darkened(0.3), 5.0)


## Mushrooms growing on the bark.
func _draw_shelves(x: float, width: float) -> void:
	var side: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var y: float = _rng.randf_range(560.0, 720.0)
	for index: int in 3:
		var at := Vector2(x + side * width * 0.47, y + index * 34.0)
		var half: float = 30.0 - index * 6.0
		_batch.add(OrganicShape.ellipse(at, Vector2(half, half * 0.4), 0.0, 18), light.lerp(color, 0.45))
		_batch.add(OrganicShape.ellipse(at + Vector2(0.0, 5.0), Vector2(half * 0.9, half * 0.24), 0.0, 18), color.darkened(0.2))


func _draw_branch(joint: Vector2, side: float, width: float) -> void:
	var reach: float = width * 0.4 + _rng.randf_range(120.0, 200.0)
	var bend: Vector2 = joint + Vector2(side * reach * 0.6, 12.0)
	var end: Vector2 = joint + Vector2(side * reach, -90.0)
	_draw_flat(OrganicShape.tapered(joint, bend, end, width * 0.2, 5.0, 16), color)
	for weight: float in [0.62, 0.8]:
		var from: Vector2 = joint.lerp(bend, weight).lerp(bend.lerp(end, weight), weight)
		var length: float = _rng.randf_range(70.0, 170.0)
		_draw_flat(OrganicShape.tapered(from, from + Vector2(9.0, length * 0.5), from + Vector2(0.0, length), 5.0, 2.0), color)
		_batch.add(OrganicShape.ellipse(from + Vector2(0.0, length), Vector2(7.0, 12.0)), color)
