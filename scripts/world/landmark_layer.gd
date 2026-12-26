class_name LandmarkLayer
extends SceneryLayer
## Buildings and other made things in the distance. One kind gives a world a face that no other world has.

enum Kind { PYRAMIDS, PAGODAS, HOUSES, TOWERS, RUINS, CASTLES, WINDMILLS, BLOCKS, BOOKS, SHIPS, FALLS, CRYSTALS, HIVES, TENTS, PIXELS }

const FOOT: float = 900.0

@export var kind: Kind
@export var tallest: float = 460.0
@export var spacing: float = 420.0
## Windows, signs and other bright details.
@export var glow: Color
## A second colour for roofs, sails, covers or water.
@export var second: Color


func _draw_scenery() -> void:
	var x: float = _rng.randf_range(0.0, 60.0)
	while x < WIDTH - spacing * 0.25:
		var tall: float = tallest * _rng.randf_range(0.6, 1.0)
		match kind:
			Kind.PYRAMIDS:
				_draw_pyramid(x, tall)
			Kind.PAGODAS:
				_draw_pagoda(x, tall)
			Kind.HOUSES:
				_draw_house(x, tall)
			Kind.TOWERS:
				_draw_tower(x, tall)
			Kind.RUINS:
				_draw_ruin(x, tall)
			Kind.CASTLES:
				_draw_castle(x, tall)
			Kind.WINDMILLS:
				_draw_windmill(x, tall)
			Kind.BLOCKS:
				_draw_blocks(x, tall)
			Kind.BOOKS:
				_draw_books(x, tall)
			Kind.SHIPS:
				_draw_ship(x, tall)
			Kind.FALLS:
				_draw_fall(x, tall)
			Kind.CRYSTALS:
				_draw_crystals(x, tall)
			Kind.HIVES:
				_draw_hive(x, tall)
			Kind.TENTS:
				_draw_tent(x, tall)
			Kind.PIXELS:
				_draw_pixel_hill(x, tall)
		x += spacing * _rng.randf_range(0.75, 1.3)
	_draw_base()


## A shape that fades into the mist below, with coordinates relative to its foot.
func _body(x: float, points: PackedVector2Array, tint: Color = color) -> void:
	var outline := PackedVector2Array()
	var top: float = FOOT
	for point: Vector2 in points:
		outline.append(Vector2(x, FOOT) + point)
		top = minf(top, FOOT + point.y)
	_batch.add_shape(outline, OrganicShape.vertical_gradient(outline, tint, haze, top, HAZE_FULL_Y))


func _box(x: float, left: float, right: float, top: float, bottom: float, tint: Color = color) -> void:
	_body(x, [Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom)], tint)


func _light(center: Vector2, size: Vector2) -> void:
	_batch.add(OrganicShape.ellipse(center, size * 2.4, 0.0, 14), Color(glow, 0.1))
	_batch.add(OrganicShape.ellipse(center, size, 0.0, 14), glow)


func _draw_pyramid(x: float, tall: float) -> void:
	var half: float = tall * 0.95
	_body(x, [Vector2(0.0, -tall), Vector2(half, 0.0), Vector2(-half, 0.0)])
	_batch.add_shape([Vector2(x, FOOT - tall), Vector2(x + half, FOOT), Vector2(x + half * 0.15, FOOT)],
			PackedColorArray([Color(color.darkened(0.3), 0.75), Color(haze, 0.0), Color(haze, 0.0)]))
	for row: int in range(1, 8):
		var y: float = -tall * (1.0 - row / 8.0)
		var reach: float = half * row / 8.0
		_batch.add_line(Vector2(x - reach, FOOT + y), Vector2(x + reach, FOOT + y), Color(color.darkened(0.25), 0.28 * (1.0 - row / 9.0)), 2.5)
	_batch.add([Vector2(x, FOOT - tall), Vector2(x + half * 0.12, FOOT - tall * 0.88), Vector2(x - half * 0.12, FOOT - tall * 0.88)], glow)


func _draw_pagoda(x: float, tall: float) -> void:
	var floors: int = 4
	var step: float = tall * 0.82 / floors
	for index: int in floors:
		var half: float = tall * (0.21 - index * 0.035)
		var low: float = -index * step
		_box(x, -half * 0.72, half * 0.72, low - step, low)
		for side: int in 3:
			_light(Vector2(x + (side - 1) * half * 0.42, FOOT + low - step * 0.42), Vector2(half * 0.09, step * 0.13))
	for index: int in floors:
		var half: float = tall * (0.21 - index * 0.035)
		var y: float = -(index + 1) * step
		_body(x, [Vector2(-half * 0.55, y - step * 0.32), Vector2(half * 0.55, y - step * 0.32), Vector2(half * 0.95, y), Vector2(half * 1.5, y - step * 0.12),
				Vector2(half * 1.1, y + step * 0.14), Vector2(-half * 1.1, y + step * 0.14), Vector2(-half * 1.5, y - step * 0.12), Vector2(-half * 0.95, y)], second)
	_batch.add_line(Vector2(x, FOOT - tall * 0.86), Vector2(x, FOOT - tall), second, 5.0)


func _draw_house(x: float, tall: float) -> void:
	var half: float = tall * 0.2
	var lean: float = _rng.randf_range(-0.16, 0.16) * tall
	var high: float = -tall * 0.62
	_body(x, [Vector2(-half * 0.8, 0.0), Vector2(-half + lean * 0.6, high), Vector2(half + lean * 0.6, high), Vector2(half * 0.8, 0.0)])
	_body(x, [Vector2(-half * 1.45 + lean * 0.6, high + 16.0), Vector2(lean * 1.5, -tall), Vector2(half * 1.45 + lean * 0.6, high + 16.0)], second)
	_box(x, half * 0.4 + lean, half * 0.75 + lean, -tall * 0.94, high, second.darkened(0.15))
	for index: int in 3:
		if index == 2 or _rng.randf() < 0.75:
			_light(Vector2(x + lean * (0.5 - index * 0.14) + (index % 2 - 0.5) * half * 0.8, FOOT + high * (0.8 - index * 0.25)), Vector2(half * 0.17, half * 0.24))


func _draw_tower(x: float, tall: float) -> void:
	var half: float = tall * _rng.randf_range(0.11, 0.2)
	_box(x, -half, half, -tall, 0.0)
	_box(x, -half * 0.6, half * 0.6, -tall * 1.07, -tall)
	_batch.add_line(Vector2(x, FOOT - tall * 1.07), Vector2(x, FOOT - tall * 1.22), color, 4.0)
	_batch.add(OrganicShape.ellipse(Vector2(x, FOOT - tall * 1.22), Vector2(5.0, 5.0), 0.0, 8), second)
	var columns: int = maxi(int(half / 17.0), 2)
	for row: int in int(tall * 0.8 / 30.0):
		for column: int in columns:
			if _rng.randf() < 0.55:
				var at := Vector2(x + (column + 0.5 - columns * 0.5) * half * 1.7 / columns, FOOT - tall * 0.95 + row * 30.0)
				var tint: Color = glow if _rng.randf() < 0.6 else second
				tint.a *= 1.0 - row * 30.0 / tall
				_batch.add([at + Vector2(-6.0, -8.0), at + Vector2(6.0, -8.0), at + Vector2(6.0, 8.0), at + Vector2(-6.0, 8.0)], tint)
	if _rng.randf() < 0.5:
		var sign_x: float = x + half + 10.0
		_batch.add_line(Vector2(sign_x, FOOT - tall * 0.85), Vector2(sign_x, FOOT - tall * 0.5), Color(second, 0.28), 34.0)
		_batch.add_line(Vector2(sign_x, FOOT - tall * 0.84), Vector2(sign_x, FOOT - tall * 0.51), second, 7.0)


func _draw_ruin(x: float, tall: float) -> void:
	var step: float = tall * 0.2
	if _rng.randf() < 0.5:
		# A stepped temple with a dark doorway.
		for index: int in 4:
			var half: float = tall * (0.62 - index * 0.12)
			_box(x, -half, half, -(index + 1) * step, -index * step, color.lightened(index * 0.05))
			_batch.add_line(Vector2(x - half, FOOT - (index + 1) * step), Vector2(x + half, FOOT - (index + 1) * step), second, 9.0)
		_box(x, -tall * 0.09, tall * 0.09, -step * 3.85, -step * 3.1, color.darkened(0.55))
		_light(Vector2(x, FOOT - step * 3.4), Vector2(tall * 0.03, tall * 0.04))
		return
	var broken: int = _rng.randi_range(0, 2)
	for index: int in 3:
		var at: float = x + (index - 1) * tall * 0.34
		var high: float = tall * (0.45 if index == broken else 0.8)
		_box(at, -tall * 0.055, tall * 0.055, -high, 0.0)
		_box(at, -tall * 0.085, tall * 0.085, -high - tall * 0.05, -high, color.lightened(0.08))
		_batch.add(OrganicShape.ellipse(Vector2(at, FOOT - high - tall * 0.05), Vector2(tall * 0.1, 8.0), 0.0, 12), second)
	if broken != 1:
		var side: float = 0.5 if broken == 0 else -0.5
		_box(x + side * tall * 0.34, -tall * 0.29, tall * 0.29, -tall * 0.95, -tall * 0.85)


func _draw_castle(x: float, tall: float) -> void:
	for index: int in [0, 4, 1, 3, 2]:
		var high: float = tall * [0.52, 0.72, 1.0, 0.8, 0.58][index]
		var at: float = (index - 2) * tall * 0.19
		var half: float = tall * (0.085 if index % 2 == 0 else 0.07)
		var tint: Color = color.lightened(0.06 * (index % 2))
		_box(x + at, -half, half, -high * 0.72, 0.0, tint)
		_box(x + at, -half * 1.25, half * 1.25, -high * 0.77, -high * 0.7, tint)
		_body(x + at, [Vector2(-half * 1.4, -high * 0.77), Vector2(0.0, -high), Vector2(half * 1.4, -high * 0.77)], second)
		_batch.add_line(Vector2(x + at, FOOT - high), Vector2(x + at, FOOT - high - 26.0), color, 3.0)
		_batch.add([Vector2(x + at, FOOT - high - 27.0), Vector2(x + at + 24.0, FOOT - high - 19.0), Vector2(x + at, FOOT - high - 11.0)], glow)
		_light(Vector2(x + at, FOOT - high * 0.6), Vector2(half * 0.24, half * 0.42))
	_box(x, -tall * 0.4, tall * 0.4, -tall * 0.26, 0.0)
	for index: int in 9:
		_box(x, -tall * 0.4 + index * tall * 0.0905, -tall * 0.4 + index * tall * 0.0905 + tall * 0.05, -tall * 0.3, -tall * 0.25)


func _draw_windmill(x: float, tall: float) -> void:
	var half: float = tall * 0.13
	_body(x, [Vector2(-half * 1.3, 0.0), Vector2(-half * 0.75, -tall * 0.7), Vector2(half * 0.75, -tall * 0.7), Vector2(half * 1.3, 0.0)])
	_body(x, [Vector2(-half, -tall * 0.68), Vector2(-half * 0.5, -tall * 0.82), Vector2(half * 0.5, -tall * 0.82), Vector2(half, -tall * 0.68)], second)
	_light(Vector2(x, FOOT - tall * 0.42), Vector2(half * 0.22, half * 0.3))
	var hub := Vector2(x, FOOT - tall * 0.72)
	var turn: float = _rng.randf_range(0.0, PI * 0.5)
	for index: int in 4:
		var way := Vector2.from_angle(turn + PI * 0.5 * index)
		var side: Vector2 = way.orthogonal() * tall * 0.075
		_batch.add_line(hub, hub + way * tall * 0.42, color.darkened(0.2), 5.0)
		_batch.add([hub + way * tall * 0.1, hub + way * tall * 0.42, hub + way * tall * 0.42 + side, hub + way * tall * 0.1 + side], Color(glow.lerp(haze, 0.25), 0.9))
	_batch.add(OrganicShape.ellipse(hub, Vector2(9.0, 9.0), 0.0, 12), color.darkened(0.3))


func _draw_blocks(x: float, tall: float) -> void:
	var size: float = tall * 0.34
	var tints: Array[Color] = [color, second, glow]
	for index: int in 3 if _rng.randf() < 0.55 else 2:
		var center := Vector2(x + _rng.randf_range(-0.16, 0.16) * size, FOOT - size * (index + 0.5))
		var turn := Transform2D(_rng.randf_range(-0.09, 0.09), center)
		var tint: Color = tints[(index + _rng.randi_range(0, 2)) % 3].lerp(haze, 0.22 + 0.16 * (2 - index))
		var half: float = size * 0.5
		var square: PackedVector2Array = [Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]
		_batch.add(turn * square, tint.darkened(0.2))
		_batch.add(turn * (Transform2D(0.0, Vector2.ONE * 0.86, 0.0, Vector2.ZERO) * square), tint)
		match _rng.randi_range(0, 2):
			0:
				_batch.add(turn * OrganicShape.ellipse(Vector2.ZERO, Vector2.ONE * half * 0.5, 0.0, 22), tint.lightened(0.45))
			1:
				_batch.add(turn * PackedVector2Array([Vector2(0.0, -half * 0.55), Vector2(half * 0.55, half * 0.45), Vector2(-half * 0.55, half * 0.45)]), tint.lightened(0.45))
			2:
				for bar: float in [0.0, PI * 0.5]:
					_batch.add_line(center + Vector2.from_angle(bar) * half * 0.55, center - Vector2.from_angle(bar) * half * 0.55, tint.lightened(0.45), half * 0.3)
	var ball := Vector2(x + size * 1.05, FOOT - size * 0.3)
	_batch.add(OrganicShape.ellipse(ball, Vector2.ONE * size * 0.36, 0.0, 26), second.lerp(haze, 0.4))
	_batch.add(OrganicShape.ellipse(ball, Vector2(size * 0.13, size * 0.36), 0.3, 22), glow.lerp(haze, 0.35))


func _draw_books(x: float, tall: float) -> void:
	var at: float = x - spacing * 0.3
	for index: int in 5:
		var wide: float = tall * _rng.randf_range(0.1, 0.17)
		var high: float = tall * _rng.randf_range(0.72, 1.0)
		var tint: Color = [color, second, color.lerp(second, 0.5), second.darkened(0.25)][_rng.randi_range(0, 3)]
		_box(at, 0.0, wide, -high, 0.0, tint)
		for band: float in [0.1, 0.16, 0.8]:
			_batch.add_line(Vector2(at, FOOT - high * (1.0 - band)), Vector2(at + wide, FOOT - high * (1.0 - band)), Color(glow, 0.75 - band * 0.6), 5.0)
		_batch.add(OrganicShape.ellipse(Vector2(at + wide * 0.5, FOOT - high * 0.62), Vector2(wide * 0.22, wide * 0.22), 0.0, 12), Color(glow, 0.7))
		at += wide + 3.0
	# One book leans against the others.
	_body(at, [Vector2(6.0, 0.0), Vector2(tall * 0.12, 0.0), Vector2(tall * 0.04, -tall * 0.75), Vector2(-tall * 0.07, -tall * 0.72)], second.lightened(0.1))


func _draw_ship(x: float, tall: float) -> void:
	var deck: float = -tall * 0.26
	var side: float = 1.0 if _rng.randf() < 0.5 else -1.0
	for index: int in 3:
		var at: float = (index - 1) * tall * 0.27
		var high: float = tall * (0.98 if index == 1 else 0.78)
		_batch.add_line(Vector2(x + at, FOOT + deck), Vector2(x + at, FOOT - high), color.darkened(0.2), 7.0)
		for sail: int in 2:
			var top: float = -high * (0.95 - sail * 0.34)
			var wide: float = tall * (0.1 + sail * 0.035)
			var low: float = top + high * 0.3
			_body(x + at, [Vector2(-wide, top), Vector2(wide, top), Vector2(wide * 1.25 + side * 13.0, (top + low) * 0.5), Vector2(wide * 1.1, low), Vector2(-wide * 1.1, low),
					Vector2(-wide * 0.95 + side * 13.0, (top + low) * 0.5)], second)
	_body(x, [Vector2(-tall * 0.52, deck * 1.35), Vector2(-tall * 0.4, deck), Vector2(tall * 0.4, deck), Vector2(tall * 0.58, deck * 1.45), Vector2(tall * 0.42, 0.0), Vector2(-tall * 0.4, 0.0)])
	for index: int in 5:
		_light(Vector2(x + (index - 2) * tall * 0.15, FOOT + deck * 0.55), Vector2(5.5, 5.5))
	_batch.add([Vector2(x, FOOT - tall * 0.98), Vector2(x + side * 34.0, FOOT - tall * 0.95), Vector2(x, FOOT - tall * 0.91)], glow)


func _draw_fall(x: float, tall: float) -> void:
	var half: float = tall * _rng.randf_range(0.38, 0.55)
	var cliff: PackedVector2Array = [Vector2(-half, 0.0), Vector2(-half * 0.94, -tall * 0.6), Vector2(-half * 0.8, -tall * 0.96), Vector2(half * 0.78, -tall), Vector2(half * 0.96, -tall * 0.55), Vector2(half, 0.0)]
	_body(x, cliff)
	_batch.add(OrganicShape.ellipse(Vector2(x, FOOT - tall * 0.975), Vector2(half * 0.86, tall * 0.05), -0.02, 24), second)
	var wide: float = half * 0.44
	_body(x, [Vector2(-wide * 0.8, -tall * 0.99), Vector2(wide * 0.8, -tall), Vector2(wide, 0.0), Vector2(-wide, 0.0)], glow)
	for index: int in 5:
		var at: float = x + (index - 2) * wide * 0.36
		_batch.add_line(Vector2(at, FOOT - tall * 0.97), Vector2(at + (index - 2) * 4.0, FOOT - tall * _rng.randf_range(0.15, 0.5)), Color(1.0, 1.0, 1.0, 0.4), 5.0)
	for index: int in 6:
		_batch.add(OrganicShape.ellipse(Vector2(x + (index - 2.5) * wide * 0.5, FOOT - 38.0), Vector2(56.0, 40.0), 0.0, 16), Color(1.0, 1.0, 1.0, 0.16))


func _draw_crystals(x: float, tall: float) -> void:
	for index: int in [0, 4, 1, 3, 2]:
		var lean: float = (index - 2) * 0.25 + _rng.randf_range(-0.05, 0.05)
		var way := Vector2(sin(lean), -cos(lean))
		var long: float = tall * (1.0 - absf(index - 2.0) * 0.22) * _rng.randf_range(0.8, 1.0)
		var foot := Vector2(x + (index - 2) * tall * 0.11, FOOT)
		var side: Vector2 = way.orthogonal() * tall * 0.07
		var tip: Vector2 = foot + way * long
		var shoulder: Vector2 = foot + way * long * 0.8
		var lit: Color = color.lightened(0.2) if index % 2 == 0 else second
		var shade: Color = lit.darkened(0.28)
		_batch.add_shape([foot + side, shoulder + side, tip, foot], PackedColorArray([haze, lit, lit, haze]))
		_batch.add_shape([foot, tip, shoulder - side, foot - side], PackedColorArray([haze, shade, shade, haze]))
		_batch.add_line(foot + way * long * 0.45, foot + way * long * 0.93, Color(glow, 0.7), 4.0)
	_batch.add(OrganicShape.ellipse(Vector2(x, FOOT - tall * 0.45), Vector2(tall * 0.55, tall * 0.6), 0.0, 26), Color(glow, 0.05))


func _draw_hive(x: float, tall: float) -> void:
	var rings: int = 7
	for index: int in rings:
		var share: float = (index + 0.5) / rings
		var half: float = tall * 0.4 * sin(PI * lerpf(0.2, 0.94, share)) + 14.0
		var y: float = -tall * (1.0 - share)
		var ring := PackedVector2Array()
		for step: int in 24:  # A roll with round ends.
			var way := Vector2.from_angle(TAU * step / 24.0)
			ring.append(Vector2(signf(way.x) * (half - tall * 0.08) + way.x * tall * 0.08, y + way.y * tall * 0.08))
		_body(x, ring, (color if index % 2 == 0 else second).lightened(0.1 * (1.0 - share)))
	_batch.add(OrganicShape.ellipse(Vector2(x, FOOT - tall * 0.42), Vector2(tall * 0.12, tall * 0.13), 0.0, 24), color.darkened(0.5))
	_light(Vector2(x, FOOT - tall * 0.4), Vector2(tall * 0.05, tall * 0.055))
	# Honey runs down one side.
	for drip: int in 3:
		var at := Vector2(x + tall * (0.17 + drip * 0.06), FOOT - tall * (0.62 - drip * 0.07))
		var long: float = tall * _rng.randf_range(0.1, 0.24)
		_batch.add_line(at, at + Vector2(0.0, long), Color(glow, 0.85), tall * 0.035)
		_batch.add(OrganicShape.ellipse(at + Vector2(0.0, long), Vector2.ONE * tall * 0.026, 0.0, 14), glow)


func _draw_tent(x: float, tall: float) -> void:
	var half: float = tall * 0.62
	var eave: float = -tall * 0.44
	for stripe: int in 8:
		var from: float = lerpf(-half, half, stripe / 8.0)
		var to: float = lerpf(-half, half, (stripe + 1) / 8.0)
		var tint: Color = color if stripe % 2 == 0 else second
		_body(x, [Vector2(from * 0.9, eave), Vector2(to * 0.9, eave), Vector2(to * 0.95, 0.0), Vector2(from * 0.95, 0.0)], tint.darkened(0.16))
		_body(x, [Vector2(0.0, -tall), Vector2(to * 0.42, eave - tall * 0.2), Vector2(to, eave), Vector2(from, eave), Vector2(from * 0.42, eave - tall * 0.2)], tint)
		_batch.add(OrganicShape.ellipse(Vector2(x + (from + to) * 0.5, FOOT + eave), Vector2((to - from) * 0.5, tall * 0.035), 0.0, 16), tint.lightened(0.08))
	_body(x, [Vector2(0.0, eave * 0.8), Vector2(half * 0.2, 0.0), Vector2(-half * 0.2, 0.0)], color.darkened(0.55))
	for bulb: int in 9:
		_light(Vector2(x + lerpf(-half, half, bulb / 8.0), FOOT + eave), Vector2(4.6, 4.6))
	_batch.add_line(Vector2(x, FOOT - tall), Vector2(x, FOOT - tall - 40.0), color, 4.0)
	_batch.add([Vector2(x, FOOT - tall - 41.0), Vector2(x + 34.0, FOOT - tall - 29.0), Vector2(x, FOOT - tall - 17.0)], glow)


func _draw_pixel_hill(x: float, tall: float) -> void:
	var cell: float = 30.0
	var columns: int = _rng.randi_range(7, 11)
	for column: int in columns:
		var rise: float = sin(PI * (column + 0.5) / columns)
		var rows: int = maxi(roundi(rise * tall / cell), 1)
		var left: float = (column - columns * 0.5) * cell
		_box(x, left, left + cell + 0.5, -rows * cell, 0.0)
		_box(x, left, left + cell + 0.5, -rows * cell, -(rows - 1) * cell, second)
		if _rng.randf() < 0.5:
			var spot: float = -_rng.randi_range(1, maxi(rows - 2, 1)) * cell
			_box(x, left, left + cell, spot, spot + cell, color.darkened(0.12))
	# A cloud and a coin made of the same squares.
	var sky: float = -tall - cell * _rng.randi_range(4, 8)
	for part: Vector3i in [Vector3i(-3, 0, 6), Vector3i(-2, 1, 4), Vector3i(-1, 2, 2)]:
		var at := Vector2(x + part.x * cell, FOOT + sky - part.y * cell)
		_batch.add([at, at + Vector2(part.z * cell, 0.0), at + Vector2(part.z * cell, -cell), at + Vector2(0.0, -cell)], Color(1.0, 1.0, 1.0, 0.85))
	var coin := Vector2(x + tall * 0.6, FOOT - tall * 0.9)
	_batch.add([coin + Vector2(-15.0, -30.0), coin + Vector2(15.0, -30.0), coin + Vector2(15.0, 30.0), coin + Vector2(-15.0, 30.0)], glow)
	_batch.add([coin + Vector2(-30.0, -15.0), coin + Vector2(30.0, -15.0), coin + Vector2(30.0, 15.0), coin + Vector2(-30.0, 15.0)], glow)
	_batch.add([coin + Vector2(-7.0, -15.0), coin + Vector2(7.0, -15.0), coin + Vector2(7.0, 15.0), coin + Vector2(-7.0, 15.0)], glow.darkened(0.25))
