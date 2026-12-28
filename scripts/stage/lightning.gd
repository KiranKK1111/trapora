class_name Lightning
extends RefCounted
## A strike with a crooked channel, thin side arms and a wide faint light around it.

const LIGHT := Color("ffe9a8")
## New shapes in a second.
const FLICKER: float = 18.0
const STEP: float = 27.0
const LEAN: float = 26.0


static func add(batch: PolygonBatch, from: Vector2, to: Vector2, clock: float, strength: float = 1.0) -> void:
	var shape: float = floorf(clock * FLICKER) * 7.0 + from.x
	var channel: PackedVector2Array = _bend(from, to, shape, LEAN)
	for stroke: Vector2 in [Vector2(74.0, 0.07), Vector2(44.0, 0.11), Vector2(24.0, 0.2), Vector2(11.0, 0.75)]:
		batch.add_polyline(channel, Color(LIGHT, stroke.y * strength), stroke.x)
	batch.add_polyline(channel, Color(1.0, 1.0, 1.0, strength), 5.0)
	var long: float = from.distance_to(to)
	for index: int in 5:
		var start: int = clampi(roundi((0.1 + 0.16 * index) * channel.size()), 1, channel.size() - 2)
		var side: float = 1.0 if _pick(shape + index * 3.0) > 0.5 else -1.0
		var reach: Vector2 = Vector2(side * (0.5 + 0.6 * _pick(shape + index)), 1.0) * long * (0.1 + 0.12 * _pick(index + shape * 2.0))
		var arm: PackedVector2Array = _bend(channel[start], channel[start] + reach, shape + index * 13.0, LEAN * 0.6)
		batch.add_polyline(arm, Color(LIGHT, 0.18 * strength), 11.0)
		batch.add_polyline(arm, Color(1.0, 0.98, 0.9, 0.8 * strength), 2.6)


static func _bend(from: Vector2, to: Vector2, shape: float, lean: float) -> PackedVector2Array:
	var line := PackedVector2Array([from])
	var count: int = maxi(roundi(from.distance_to(to) / STEP), 3)
	var side: Vector2 = (to - from).normalized().orthogonal()
	for index: int in range(1, count):
		var share: float = (index + 0.6 * (_pick(shape + index * 5.3) - 0.5)) / count
		# Wide bends with small kinks in them. Both ends stay where they are.
		var off: float = (_pick(shape + index * 1.7) - 0.5) * 1.1 + sin(share * 9.0 + shape) * 0.55
		line.append(from.lerp(to, share) + side * off * lean * minf(share, 1.0 - share) * 4.0 / (1.0 + 2.0 * minf(share, 1.0 - share)))
	line.append(to)
	return line


static func _pick(number: float) -> float:
	return fposmod(sin(number * 12.9898) * 43758.5453, 1.0)
