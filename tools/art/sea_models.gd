@warning_ignore_start("unsafe_call_argument", "integer_division", "shadowed_variable", "unused_parameter", "shadowed_variable_base_class")
extends "res://tools/art/small_models.gd"
## Corals and creatures of the sea, in their own colours.


static func _c(code: String) -> Color:
	return Color(code).srgb_to_linear()


func coral(kit: Kit, index: int) -> void:
	match index:
		0:
			for foot: int in 3:
				_branch_coral(kit, Vector3((foot - 1) * 0.55, -0.1, (foot % 2) * 0.3), Vector3((foot - 1) * 0.55, 1.0, 0.0), [0.76, 1.15, 0.72][foot], 0.2, 0, _c("e8674a"))
		1:
			_brain(kit, Vector3(-0.25, 0.75, 0.0), Vector3(1.6, 1.35, 1.2), _c("e2b04e"), _c("7a4a22"))
			_brain(kit, Vector3(1.45, 0.3, 0.6), Vector3(0.6, 0.52, 0.5), _c("d58a9a"), _c("6b2f45"))
		2: _table_coral(kit)
		3: _sea_fan(kit)
		4:
			for pipe: int in 9:
				var x: float = (pipe - 4) * 0.4
				_pipe(kit, Vector3(x * 0.6, -0.1, 0.25 * (pipe % 3) - 0.2), Vector3(x, [1.3, 2.1, 1.7, 3.2, 3.8, 2.5, 3.0, 1.6, 1.0][pipe], 0.3 * (pipe % 3) - 0.2), 0.27, _c("b38ae0") if pipe % 2 == 0 else _c("8f63cf"), _c("2a1540"))
		5: _anemone(kit)
		6: _kelp(kit)
		7:
			kit.blob(Vector3(0.0, 0.35, -0.1), Vector3(1.9, 0.85, 0.9), _c("8b8578"), 0.55, 1.1, 70)
			kit.blob(Vector3(-1.1, 0.2, 0.5), Vector3(0.75, 0.5, 0.5), _c("7d7a70"), 0.5, 1.6, 50)
			_branch_coral(kit, Vector3(0.75, 0.75, 0.2), Vector3(0.3, 1.0, 0.0), 0.5, 0.11, 0, _c("f0a03c"))
			_brain(kit, Vector3(-0.5, 1.05, 0.3), Vector3(0.52, 0.42, 0.42), _c("5fb08a"), _c("1f4f40"))
			for pipe: int in 3:
				_pipe(kit, Vector3(-1.2 + pipe * 0.22, 0.5, 0.35), Vector3(-1.35 + pipe * 0.3, [1.5, 1.95, 1.3][pipe], 0.4), 0.13, _c("f2cf4a"), _c("6a4410"))
			for arm: int in 5:
				var a: float = TAU * arm / 5.0 + 0.3
				kit.tube(Kit.curve(Vector3(0.25, 0.62, 0.86), Vector3(0.25 + sin(a) * 0.16, 0.62 + cos(a) * 0.14, 0.95), Vector3(0.25 + sin(a) * 0.36, 0.62 + cos(a) * 0.33, 0.86), 8), Kit.taper(0.1, 0.035, 8), 12, _c("e2452f"), 0.2, Vector2(20.0, 20.0))


func _table_coral(kit: Kit) -> void:
	for table: int in 3:
		var at := Vector3([0.1, -0.95, 1.05][table], [2.35, 1.35, 1.6][table], [0.0, 0.35, 0.3][table])
		var wide: float = [1.95, 1.05, 0.95][table]
		kit.tube(Kit.curve(Vector3(at.x * 0.35, -0.1, 0.0), Vector3(at.x * 0.3, at.y * 0.6, 0.0), at, 12), Kit.taper(0.36, 0.3, 12), 24, _c("8a6f9a"), 0.3, Vector2(9.0, 3.0))
		kit.surface(120, 24, func(u: float, v: float) -> Vector3:
			var r: float = sin(v * PI) * wide * (1.0 + 0.09 * sin(u * TAU * 4.0 + table) + 0.05 * sin(u * TAU * 11.0))
			return at + Vector3(cos(u * TAU) * r, 0.11 * -cos(v * PI) + 0.11 * r * r / wide, sin(u * TAU) * r * 0.75),
			func(_u: float, v: float, _here: Vector3) -> Color: return _c("5b4a78").lerp(_c("a58ad0"), smoothstep(0.4, 0.6, v)))
		for tip: int in int(330 * wide):
			var a: float = tip * 2.39996
			var r: float = sqrt((tip + 0.5) / (330.0 * wide)) * wide * 0.97
			var foot: Vector3 = at + Vector3(cos(a) * r, 0.1 + 0.11 * r * r / wide, sin(a) * r * 0.75)
			var lean := Vector3(cos(a) * r * 0.05, kit.rng.randf_range(0.12, 0.24), 0.0)
			kit.tube(PackedVector3Array([foot, foot + lean * 0.6, foot + lean]), PackedFloat32Array([0.045, 0.04, 0.012]), 7, _c("b79ae2").lerp(_c("f0e6ff"), kit.rng.randf_range(0.0, 0.6)))


func _sea_fan(kit: Kit) -> void:
	kit.blob(Vector3(0.0, 0.0, 0.0), Vector3(0.6, 0.22, 0.4), _c("6a6070"), 0.4, 2.0)
	# Twigs spread in one plane and stay close to each other, as in the real animal.
	var ends: Array = [[Vector3(0.0, 0.0, 0.0), 0.0, 0.13, 0]]
	while not ends.is_empty():
		var end: Array = ends.pop_back()
		var from: Vector3 = end[0]
		var angle: float = end[1]
		var width: float = end[2]
		var depth: int = end[3]
		var length: float = kit.rng.randf_range(0.26, 0.44)
		var to: Vector3 = from + Vector3(sin(angle), cos(angle), 0.0) * length + Vector3(0.0, 0.0, kit.rng.randf_range(-0.03, 0.03))
		if Vector2(to.x / 2.05, (to.y - 1.95) / 2.1).length() > kit.rng.randf_range(0.9, 1.0) or depth > 13:
			continue
		var tint: Color = _c("c02f7a").lerp(_c("ff8ac0"), clampf(depth / 11.0, 0.0, 1.0))
		kit.tube(Kit.curve(from, from.lerp(to, 0.5) + Vector3(kit.rng.randf_range(-0.03, 0.03), 0.0, 0.0), to, 3), Kit.taper(width, width * 0.86, 3), 8, tint, 0.1, Vector2(8.0, 12.0))
		var spread: float = 0.3 if depth > 0 else 0.62
		var count: int = 3 if depth in [0, 1, 2] else 2 if kit.rng.randf() < (0.62 if depth < 8 else 0.4) else 1
		for index: int in count:
			var turn: float = (index - (count - 1) * 0.5) * spread * 1.4
			ends.append([to, clampf(angle * 0.97 + turn + kit.rng.randf_range(-0.12, 0.12), -1.35, 1.35), maxf(width * (0.8 if count > 1 else 0.95), 0.022), depth + 1])


func _anemone(kit: Kit) -> void:
	kit.lathe(PackedVector2Array([Vector2(0.95, -0.1), Vector2(0.78, 0.25), Vector2(0.82, 0.75), Vector2(0.98, 1.05), Vector2(0.7, 1.18), Vector2(0.05, 1.15)]), Vector3.ZERO, 80, func(u: float, v: float, _at: Vector3) -> Color:
		return _c("b0447a").lerp(_c("e886a8"), 0.5 + 0.5 * cos(u * TAU * 20.0)).darkened(0.35 * (1.0 - v)), 0.06)
	for arm: int in 150:
		var a: float = arm * 2.39996
		var r: float = sqrt((arm + 0.5) / 150.0)
		var foot := Vector3(cos(a) * r * 0.9, 1.08, sin(a) * r * 0.75)
		var out := Vector3(cos(a), 0.0, sin(a) * 0.8) * r
		var tall: float = kit.rng.randf_range(1.0, 1.5) * (1.25 - r * 0.45)
		var sway := Vector3(0.28 * sin(a * 3.0), 0.0, 0.0)
		var path: PackedVector3Array = Kit.curve(foot, foot + out * 0.5 + Vector3(0.0, tall, 0.0) - sway, foot + out * 1.25 + Vector3(0.0, tall * lerpf(1.1, 0.55, r), 0.0) + sway, 14)
		var first: int = kit.points.size()
		kit.tube(path, Kit.taper(0.085, 0.05, 14), 10, _c("e8d0a8"), 0.0)
		for at: int in range(first, kit.points.size()):
			var t: float = float((at - first) / 11) / 14.0
			kit.colors[at] = _c("a8703a").lerp(_c("f0dcae"), t).lerp(_c("ff6fc0"), smoothstep(0.86, 0.93, t))
		kit.blob(path[14], Vector3.ONE * 0.068, _c("ff7ac6"), 0.0, 1.0, 10)


func _kelp(kit: Kit) -> void:
	for stalk: int in 6:
		var foot := Vector3((stalk - 2.5) * 0.4, -0.1, kit.rng.randf_range(-0.3, 0.3))
		var tall: float = [3.2, 4.1, 3.7, 4.3, 3.4, 2.7][stalk]
		var phase: float = stalk * 1.7
		var path := PackedVector3Array()
		for step: int in 41:
			var t: float = step / 40.0
			path.append(foot + Vector3(0.24 * sin(t * 5.0 + phase) * t + (stalk - 2.5) * 0.08 * t, t * tall, 0.0))
		kit.tube(path, Kit.taper(0.05, 0.02, 40), 8, _c("6b7a2a"), 0.0)
		for step: int in range(3, 41, 2):
			var hand: float = 1.0 if step % 4 == 1 else -1.0
			var way := Vector3(hand, 0.75, kit.rng.randf_range(-0.4, 0.6)).normalized()
			var long: float = kit.rng.randf_range(0.5, 0.75)
			var from: Vector3 = path[step]
			var light: float = kit.rng.randf_range(0.0, 1.0)
			kit.blob(from + way * 0.05, Vector3(0.05, 0.075, 0.05), _c("a8b04a"), 0.0, 1.0, 10)
			kit.surface(8, 16, func(u: float, v: float) -> Vector3:
				var across: float = u * 2.0 - 1.0
				return from + way * v * long + Vector3(0.0, across * 0.1 * sin(pow(v, 0.75) * PI) - 0.12 * v * v + 0.018 * sin(v * 26.0 + across * 3.0) * absf(across), 0.03 * sin(v * 20.0) * across),
				func(u: float, v: float, _at: Vector3) -> Color: return _c("4a6a1e").lerp(_c("9ab23a"), light * 0.5 + v * 0.5).darkened(0.25 * (1.0 - smoothstep(0.0, 0.12, absf(u * 2.0 - 1.0)))))


func beast(kit: Kit, index: int) -> void:
	match index:
		0: _shark(kit)
		1: _puffer(kit, 0.78, 0.0)
		2: _puffer(kit, 1.28, 1.0)
		3: _eel(kit)
		4: _clam(kit)
		5: _jellyfish(kit)
		6: _pike(kit)


## A body along x, from the nose (t = 0, right) to the tail (t = 1, left), as rings around a bent line.
func _body(kit: Kit, spine: Callable, high: Callable, wide: Callable, tint: Callable, rings: int = 150) -> void:
	kit.surface(80, rings, func(u: float, v: float) -> Vector3:
		var t: float = clampf(v, 0.0, 1.0)
		var middle: Vector3 = spine.call(t)
		var y: float = -cos(u * TAU)
		return middle + Vector3(0.0, y * (high.call(t, y) as float), sin(u * TAU) * (wide.call(t) as float)),
		func(u: float, v: float, at: Vector3) -> Color: return (tint.call(v, -cos(u * TAU), at) as Color).srgb_to_linear())


func _plain_fin(kit: Kit, root: Vector3, back: Vector3, tip: Vector3, bend: float, thick: float, color: Color) -> void:
	# A curved triangle with a rounded front edge.
	for side: float in [1.0, -1.0]:
		kit.surface(24, 24, func(u: float, v: float) -> Vector3:
			var low: Vector3 = root.lerp(back, u)
			var top: Vector3 = tip + (back - root) * 0.12 * u
			var at: Vector3 = low.lerp(top, v)
			at += (root - back).normalized() * sin(v * PI * 0.8) * bend * (1.0 - u * 0.4)
			return at + Vector3(0.0, 0.0, side * thick * sin(u * PI) * (1.0 - v)),
			func(u: float, v: float, _at: Vector3) -> Color: return color.darkened(0.25 * v + 0.12 * u).srgb_to_linear())


## The hunter of the lakes: long, with a flat snout, and with its fins far back.
func _pike(kit: Kit) -> void:
	var spine := func(t: float) -> Vector3:
		return Vector3(2.8 - t * 5.0, 0.07 * sin(t * 3.6), 0.05 * sin(t * 4.0))
	var girth := func(t: float) -> float:
		var snout: float = 0.1 + 0.4 * smoothstep(0.0, 0.3, t)
		return snout * (1.0 - 0.74 * smoothstep(0.6, 1.0, t)) * smoothstep(-0.02, 0.03, t)
	var high := func(t: float, y: float) -> float:
		return (girth.call(t) as float) * (0.92 if y > 0.0 else 1.0)
	var tint := func(t: float, y: float, _at: Vector3) -> Color:
		var color: Color = Color("33441f").lerp(Color("71813a"), smoothstep(0.85, 0.1, y)).lerp(Color("f0ead0"), smoothstep(-0.3, -0.85, y))
		# Rows of pale spots, as light falls through reeds.
		var row: float = floorf(y * 4.5 + 10.0)
		var place := Vector2(fposmod(t * 24.0 + row * 0.5, 1.0) - 0.5, (fposmod(y * 4.5 + 10.0, 1.0) - 0.5) * 0.55)
		color = color.lerp(Color("d8d58a"), 0.8 * (1.0 - smoothstep(0.13, 0.25, place.length())) * smoothstep(0.26, 0.32, t) * smoothstep(-0.62, -0.4, y) * (1.0 - smoothstep(0.7, 0.85, y)))
		# The long mouth and the edge of the gills.
		color = color.darkened(0.8 * exp(-pow((y + 0.2 + t * 1.2) * 15.0, 2.0)) * (1.0 - smoothstep(0.135, 0.15, t)))
		return color.darkened(0.45 * exp(-pow((t - 0.265 - 0.012 * cos(y * 2.0)) * 110.0, 2.0)))
	_body(kit, spine, high, func(t: float) -> float: return (girth.call(t) as float) * 0.72, tint, 220)
	for row: float in [1.0, -1.0]:
		for tooth: int in 9:
			var t: float = 0.02 + tooth * 0.0125
			var at: Vector3 = (spine.call(t) as Vector3) + Vector3(0.0, (-0.2 - t * 1.2) * (girth.call(t) as float), (girth.call(t) as float) * 0.72 + 0.01)
			kit.leaf(at, Vector3(0.0, -row, 0.05), Vector3(1.0, 0.0, 0.0), 0.085, 0.04, Vector3(0.0, 0.2, 1.0), _c("fffdf2"), 0.1)
	_plain_fin(kit, Vector3(-0.95, 0.34, 0.0), Vector3(-1.65, 0.2, 0.0), Vector3(-1.75, 0.92, 0.0), 0.16, 0.03, Color("8a5a2c"))
	_plain_fin(kit, Vector3(-1.0, -0.34, 0.0), Vector3(-1.6, -0.2, 0.0), Vector3(-1.75, -0.8, 0.0), 0.14, 0.03, Color("a8602c"))
	_plain_fin(kit, Vector3(-2.1, 0.08, 0.0), Vector3(-2.15, -0.06, 0.0), Vector3(-3.0, 0.68, 0.0), 0.1, 0.03, Color("96562a"))
	_plain_fin(kit, Vector3(-2.1, -0.08, 0.0), Vector3(-2.15, 0.06, 0.0), Vector3(-3.0, -0.62, 0.0), 0.1, 0.03, Color("96562a"))
	_plain_fin(kit, Vector3(1.35, -0.3, 0.3), Vector3(1.05, -0.32, 0.3), Vector3(0.75, -0.76, 0.42), 0.08, 0.03, Color("a8602c"))
	_plain_fin(kit, Vector3(0.1, -0.42, 0.2), Vector3(-0.2, -0.42, 0.2), Vector3(-0.45, -0.82, 0.3), 0.08, 0.03, Color("a8602c"))
	_fish_eye(kit, Vector3(1.93, 0.2, 0.27), 0.12, Color("f2c23a"))


func _shark(kit: Kit) -> void:
	var spine := func(t: float) -> Vector3:
		return Vector3(2.75 - t * 5.1, 0.1 * sin(t * 3.4) - 0.02, 0.06 * sin(t * 4.0))
	var girth := func(t: float) -> float:
		return pow(sin(pow(clampf(t, 0.0, 1.0), 0.6) * PI * 0.955 + 0.03), 1.05) * 0.68 + 0.02
	var high := func(t: float, y: float) -> float:
		return (girth.call(t) as float) * (0.96 if y > 0.0 else 0.84)
	var tint := func(t: float, y: float, at: Vector3) -> Color:
		var line: float = -0.12 + 0.13 * sin(t * 6.0) + 0.05 * kit.noise.get_noise_2d(at.x * 3.0, at.z * 3.0)
		var color: Color = Color("50687e").lerp(Color("37495c"), smoothstep(0.1, 1.0, y)).lerp(Color("eef3f4"), 1.0 - smoothstep(line - 0.06, line + 0.06, y))
		color = color.darkened(0.08 * maxf(kit.noise.get_noise_2d(at.x * 9.0, at.y * 9.0), 0.0))
		# Five gills, the mouth and the nostril.
		for gill: int in 5:
			var place: float = 0.285 + gill * 0.018 - y * 0.012
			if y > -0.55 and y < 0.42:
				color = color.darkened(0.6 * exp(-pow((t - place) * 330.0, 2.0)))
		return color
	_body(kit, spine, high, func(t: float) -> float: return (girth.call(t) as float) * 0.78, tint, 220)
	# An open mouth below the nose with rows of teeth.
	kit.surface(60, 20, func(u: float, v: float) -> Vector3:
		var a: float = lerpf(-0.25, 1.0, u)
		var gape: float = 0.16 * sin(clampf((a + 0.25) / 1.25, 0.0, 1.0) * PI * 0.94)
		return Vector3(2.32 - (a + 0.25) * 0.62, -0.3 - 0.13 * a + (v - 0.5) * 2.0 * gape, 0.36 + 0.12 * a),
		func(_u: float, v: float, _at: Vector3) -> Color: return _c("5a1420").darkened(0.5 * sin(v * PI)))
	for row: float in [1.0, -1.0]:
		for tooth: int in 12:
			var a: float = lerpf(-0.12, 0.86, tooth / 11.0)
			var gape: float = 0.16 * sin((a + 0.25) / 1.25 * PI * 0.94)
			var at := Vector3(2.32 - (a + 0.25) * 0.62, -0.3 - 0.13 * a + row * gape, 0.39 + 0.12 * a)
			kit.leaf(at, Vector3(0.0, -row, 0.05), Vector3(1.0, 0.0, 0.0), 0.12, 0.07, Vector3(0.0, 0.2, 1.0), _c("fffdf2"), 0.1)
	_plain_fin(kit, Vector3(0.75, 0.55, 0.0), Vector3(-0.3, 0.52, 0.0), Vector3(-0.32, 1.48, 0.0), 0.16, 0.05, Color("41566a"))
	_plain_fin(kit, Vector3(-1.45, 0.32, 0.0), Vector3(-1.75, 0.26, 0.0), Vector3(-1.9, 0.56, 0.0), 0.03, 0.02, Color("41566a"))
	_plain_fin(kit, Vector3(-1.3, -0.24, 0.0), Vector3(-1.6, -0.2, 0.0), Vector3(-1.72, -0.5, 0.0), 0.03, 0.02, Color("8a9aa6"))
	_plain_fin(kit, Vector3(0.95, -0.28, 0.36), Vector3(0.35, -0.3, 0.36), Vector3(-0.2, -1.12, 0.85), 0.12, 0.04, Color("4d6376"))
	_plain_fin(kit, Vector3(-2.15, 0.1, 0.0), Vector3(-2.45, 0.0, 0.0), Vector3(-3.05, 1.12, 0.0), 0.06, 0.03, Color("41566a"))
	_plain_fin(kit, Vector3(-2.15, 0.0, 0.0), Vector3(-2.42, 0.08, 0.0), Vector3(-2.72, -0.72, 0.0), 0.05, 0.03, Color("4a6073"))
	_fish_eye(kit, Vector3(1.98, 0.12, 0.35), 0.075, Color("c8d2c0"))


func _puffer(kit: Kit, size: float, swell: float) -> void:
	var spine := func(t: float) -> Vector3: return Vector3(size * (1.0 - t * 2.15), 0.0, 0.0)
	var girth := func(t: float) -> float:
		var body: float = pow(sin(clampf(pow(t, lerpf(0.72, 0.86, swell)) * PI * lerpf(0.95, 0.9, swell) + 0.05, 0.0, PI)), lerpf(0.9, 0.58, swell))
		return maxf(body * size * lerpf(0.62, 1.0, swell), 0.05)
	var tint := func(t: float, y: float, at: Vector3) -> Color:
		var color: Color = Color("d9a23a").lerp(Color("fbf3dc"), smoothstep(0.12, -0.35, y))
		var spots: float = kit.noise.get_noise_3dv(at / size * 2.6)
		if y > -0.2:
			color = color.lerp(Color("6b3f1a"), smoothstep(0.1, 0.2, spots) * smoothstep(-0.2, 0.15, y) * 0.85)
		return color
	_body(kit, spine, func(t: float, y: float) -> float: return girth.call(t), func(t: float) -> float: return (girth.call(t) as float) * 0.9, tint)
	# Spines lie flat on a calm fish and stand up on an angry one.
	for thorn: int in 260:
		var t: float = kit.rng.randf_range(0.2, 0.86)
		var a: float = kit.rng.randf_range(-0.75, 0.75) * PI + PI * 0.5
		var out := Vector3(0.0, cos(a - PI * 0.5) * signf(kit.rng.randf() - 0.5), absf(sin(a - PI * 0.5)) * 0.9 + 0.15).normalized()
		out = Vector3((0.5 - t) * 1.3 * swell, out.y, out.z).normalized()
		var r: float = girth.call(t)
		var at: Vector3 = (spine.call(t) as Vector3) + Vector3(0.0, out.y * r * 0.98, out.z * r * 0.88)
		var way: Vector3 = out.lerp(Vector3(-1.0, 0.0, 0.0), lerpf(0.8, 0.06, swell)).normalized()
		var long: float = lerpf(0.09, 0.27, swell) * kit.rng.randf_range(0.8, 1.2)
		kit.tube(PackedVector3Array([at, at + way * long * 0.5, at + way * long]), PackedFloat32Array([0.026, 0.016, 0.002]) if swell > 0.5 else PackedFloat32Array([0.013, 0.01, 0.002]), 6, _c("fff3d0"))
	for hand: float in [1.0, -1.0]:
		_fin(kit, func(u: float, v: float) -> Vector3:
			var a: float = lerpf(-0.9, 0.8, u)
			return Vector3(size * -0.05 - cos(a) * v * size * 0.42, -0.06 * size + sin(a) * v * size * 0.42, size * lerpf(0.55, 0.84, swell) + 0.12 * v) if hand > 0.0 else Vector3(size * -0.72 - v * size * 0.18 - u * 0.16, girth.call(0.82) * 0.8 + v * size * 0.3, 0.0), 2, kit, 0.6)
	_fin(kit, func(u: float, v: float) -> Vector3:
		return Vector3(size * -1.08 - v * size * 0.45, (u - 0.5) * size * (0.16 + v * 0.62), 0.0), 2, kit, 0.6)
	# A small round mouth with two big teeth.
	kit.blob(Vector3(size * 0.99, -0.03 * size, 0.04), Vector3(0.1, 0.13, 0.13) * size, _c("e8b8a0"), 0.0, 1.0, 20)
	for tooth: float in [-1.0, 1.0]:
		kit.blob(Vector3(size * 1.07, (-0.03 + tooth * 0.035) * size, 0.07), Vector3(0.045, 0.035, 0.07) * size, _c("fffef4"), 0.0, 1.0, 12)
	var eye := Vector3(size * 0.6, size * 0.3, size * lerpf(0.42, 0.62, swell))
	_fish_eye(kit, eye, size * 0.17, Color("9fe0c8"))


func _eel(kit: Kit) -> void:
	var spine := func(t: float) -> Vector3: return Vector3(2.9 - t * 6.4, 0.13 * sin(t * 7.0) * t, 0.0)
	var girth := func(t: float) -> float:
		return 0.44 * sqrt(clampf(t * 9.0 + 0.1, 0.0, 1.0)) * (1.0 + 0.16 * exp(-pow((t - 0.13) * 12.0, 2.0)))
	var tint := func(t: float, y: float, at: Vector3) -> Color:
		var color: Color = Color("5f7a34").lerp(Color("c9c06a"), smoothstep(0.3, -0.9, y))
		var spots: float = kit.noise.get_noise_3dv(at * 3.2)
		color = color.lerp(Color("2a3a18"), smoothstep(0.06, 0.16, spots) * 0.8)
		return color.lerp(Color("e8dd88"), smoothstep(0.2, 0.26, -spots) * 0.7)
	_body(kit, spine, func(t: float, y: float) -> float: return (girth.call(t) as float) * (1.0 if y > 0.0 else 0.92), func(t: float) -> float: return (girth.call(t) as float) * 0.8, tint)
	_fin(kit, func(u: float, v: float) -> Vector3:
		var at: Vector3 = spine.call(0.16 + u * 0.84)
		return at + Vector3(-0.1 * v, 0.4 + v * 0.24 * sin(clampf(u * 6.0, 0.0, 1.0) * PI * 0.5) * (1.0 + 0.1 * sin(u * 90.0)), 0.0), 2, kit, 0.6)
	# The open mouth.
	kit.surface(50, 16, func(u: float, v: float) -> Vector3:
		var gape: float = 0.2 * pow(1.0 - u, 0.7) + 0.01
		return Vector3(2.93 - u * 0.85, -0.04 - 0.1 * u + (v - 0.5) * 2.0 * gape, 0.2 + 0.2 * sqrt(u)),
		func(_u: float, v: float, _at: Vector3) -> Color: return _c("7a1c2a").darkened(0.55 * sin(v * PI)))
	for row: float in [1.0, -1.0]:
		for tooth: int in 9:
			var u: float = tooth / 10.0
			var gape: float = 0.2 * pow(1.0 - u, 0.7) + 0.01
			kit.leaf(Vector3(2.91 - u * 0.85, -0.04 - 0.1 * u + row * gape, 0.23 + 0.2 * sqrt(u)), Vector3(0.0, -row, 0.05), Vector3.RIGHT, 0.17 * (1.0 - u * 0.4), 0.06, Vector3(0.0, 0.2, 1.0), _c("fffbe8"), 0.1)
	_fish_eye(kit, Vector3(2.33, 0.23, 0.33), 0.09, Color("f2e25a"))


## The lower shell with its pearl on the left half of the picture, the upper shell on the right half.
func _clam(kit: Kit) -> void:
	for half: int in 2:
		var x: float = -1.6 + half * 3.2
		var flip: float = -1.0 if half == 0 else 1.0
		var y0: float = 0.12 if half == 0 else -0.35
		kit.surface(220, 40, func(u: float, v: float) -> Vector3:
			var rib: float = 0.5 + 0.5 * cos(u * TAU * 14.0)
			var r: float = sin(v * PI * 0.5) * 1.42 * (1.0 + 0.05 * rib)
			var edge: float = 0.13 * cos(u * TAU * 14.0) * pow(v, 4.0)
			return Vector3(x + cos(u * TAU) * r, y0 + flip * (cos(v * PI * 0.5) * 0.95 * (1.0 + 0.05 * rib)) + edge, sin(u * TAU) * r * 0.75),
			func(u: float, v: float, _at: Vector3) -> Color:
				var rib: float = 0.5 + 0.5 * cos(u * TAU * 14.0)
				return _c("6a5a72").lerp(_c("d9c6d2"), rib * 0.75 + 0.2 * sin(v * 30.0)))
		if half == 0:
			# Flesh with a wavy, spotted edge, and the pearl.
			kit.surface(200, 24, func(u: float, v: float) -> Vector3:
				var r: float = v * 1.36
				return Vector3(x + cos(u * TAU) * r, y0 + 0.05 + 0.17 * sin(v * PI) + 0.1 * cos(u * TAU * 14.0) * pow(v, 3.0) - 0.16 * sin(u * TAU) * v, sin(u * TAU) * r * 0.75),
				func(u: float, v: float, at: Vector3) -> Color:
					var dots: float = kit.noise.get_noise_2d(at.x * 7.0, at.z * 7.0)
					return _c("2f9ab0").lerp(_c("8a3fc0"), smoothstep(0.35, 0.9, v)).lerp(_c("9ff0e0"), smoothstep(0.15, 0.25, dots) * smoothstep(0.4, 0.8, v)))
			kit.blob(Vector3(x, y0 + 0.36, 0.45), Vector3.ONE * 0.27, _c("fdf6ee"), 0.0, 1.0, 40)


func _jellyfish(kit: Kit) -> void:
	kit.surface(120, 60, func(u: float, v: float) -> Vector3:
		var a: float = v * PI * 0.62
		var frill: float = 0.05 * cos(u * TAU * 16.0) * smoothstep(0.75, 1.0, v)
		return Vector3(cos(u * TAU) * sin(a) * 1.05, 0.45 + cos(a) * 0.88 + frill, sin(u * TAU) * sin(a) * 0.9),
		func(u: float, v: float, _at: Vector3) -> Color:
			var color: Color = _c("ffb8e6").lerp(_c("d45ad0"), v)
			color = color.lerp(_c("fff0fa"), 0.6 * pow(0.5 + 0.5 * cos(u * TAU * 16.0), 6.0) * smoothstep(0.3, 0.7, v))
			return color.lerp(_c("fff4d0"), 1.0 - smoothstep(0.1, 0.16, absf(v - 0.36) + 0.12 * absf(sin(u * TAU * 2.0)))))
	for arm: int in 5:
		var x: float = (arm - 2) * 0.2
		kit.surface(8, 60, func(u: float, v: float) -> Vector3:
			return Vector3(x + 0.13 * sin(v * 5.0 + arm) + (u - 0.5) * 0.24 * (1.0 - v * 0.75) * (1.0 + 0.4 * sin(v * 38.0 + arm)), 0.4 - v * 1.75, 0.2 + (u - 0.5) * 0.2 * cos(v * 20.0)),
			func(_u: float, v: float, _at: Vector3) -> Color: return _c("ffd0ec").lerp(_c("c050c8"), v))
	for string: int in 22:
		var a: float = TAU * string / 22.0
		var path := PackedVector3Array()
		for step: int in 25:
			var t: float = step / 24.0
			path.append(Vector3(cos(a) * (0.97 - t * 0.18) + 0.1 * sin(t * 7.0 + string) * t, 0.18 - t * (1.45 + 0.25 * sin(string * 2.3)), sin(a) * 0.8))
		kit.tube(path, Kit.taper(0.018, 0.006, 24), 5, _c("f59ae0"))


## A monster of the deep. Its head is a cave full of teeth. Picture 0 has no lower jaw, picture 1 is the jaw.
func angler(kit: Kit, index: int) -> void:
	var skin := func(at: Vector3, shade: float) -> Color:
		var wart: float = kit.noise.get_noise_3dv(at * 1.7)
		var color: Color = Color("2b3140").lerp(Color("4c5568"), clampf(shade + wart * 0.8, 0.0, 1.0))
		return color.lerp(Color("6e4a5a"), smoothstep(0.2, 0.5, wart) * 0.5).srgb_to_linear()
	var bump := func(way: Vector3) -> float:
		return 0.05 * kit.noise.get_noise_3dv(way * 3.0) + 0.05 * pow(maxf(kit.noise.get_noise_3dv(way * 6.0), 0.0), 0.7)
	if index == 1:
		# The jaw: a bowl that turns around the hinge at (-1.1, -0.4).
		kit.surface(110, 60, func(u: float, v: float) -> Vector3:
			var a: float = u * TAU
			var r: float = sin(v * PI * 0.5)
			var way := Vector3(cos(a) * r, -cos(v * PI * 0.5), sin(a) * r)
			return Vector3(1.0, -0.75, 0.0) + way * Vector3(2.75, 2.1, 1.9) * (1.0 + (bump.call(way) as float) * 0.7) + Vector3(0.0, 0.5 * way.x * r, 0.0),
			func(_u: float, v: float, at: Vector3) -> Color: return skin.call(at, 0.2 + 0.4 * v))
		kit.surface(60, 20, func(u: float, v: float) -> Vector3:
			var r: float = v * 0.97
			return Vector3(1.0 + cos(u * TAU) * 2.7 * r, -0.72 + 0.5 * cos(u * TAU) * r - 0.35 * (1.0 - v) + 0.2 * -sin(u * TAU) * r, sin(u * TAU) * 1.85 * r),
			func(_u: float, v: float, _at: Vector3) -> Color: return _c("8a2438").lerp(_c("3a0a18"), 1.0 - v))
		_teeth(kit, Vector3(1.0, -0.75, 0.0), Vector3(2.68, 0.5, 1.84), 1.0)
		return
	# Body with a dark throat, a tail and ragged fins.
	kit.surface(140, 120, func(u: float, v: float) -> Vector3:
		var way := Vector3(cos(v * PI), -cos(u * TAU) * sin(v * PI), sin(u * TAU) * sin(v * PI))
		var size := Vector3(3.3, 2.9, 2.1)
		var at: Vector3 = way * size * (1.0 + (bump.call(way) as float))
		# The front is cut open for the mouth, the back grows thin.
		if way.x < -0.2:
			at.y *= lerpf(1.0, 0.45, smoothstep(0.2, 1.0, -way.x))
			at.x -= 0.6 * smoothstep(0.2, 1.0, -way.x)
		if at.x > -1.2 and at.y < 0.15:
			at.y = lerpf(at.y, 0.15 - 0.1 * way.x, smoothstep(-1.2, -0.2, at.x))
		return at + Vector3(-0.2, 0.2, 0.0),
		func(_u: float, _v: float, at: Vector3) -> Color: return skin.call(at, 0.35 + at.y * 0.13))
	kit.surface(60, 24, func(u: float, v: float) -> Vector3:
		var r: float = v
		return Vector3(0.9 + cos(u * TAU) * 2.35 * r, 0.28 + 0.35 * (1.0 - v) - 0.22 * -sin(u * TAU) * r, sin(u * TAU) * 1.8 * r + 0.1),
		func(_u: float, v: float, _at: Vector3) -> Color: return _c("a03048").lerp(_c("2a0610"), 1.0 - v))
	_teeth(kit, Vector3(0.85, 0.35, 0.0), Vector3(2.5, 0.0, 1.9), -1.0)
	for fin: int in 3:
		_fin(kit, func(u: float, v: float) -> Vector3:
			var torn: float = 1.0 + 0.2 * sin(u * 31.0) + 0.12 * sin(u * 67.0)
			if fin == 0:
				var a: float = lerpf(-0.95, 0.95, u) + PI
				return Vector3(-3.55 + cos(a) * v * 1.25 * torn, 0.25 + sin(a) * (0.25 + v * 1.45), 0.1 * sin(v * 4.0))
			if fin == 1:
				return Vector3(lerpf(-0.3, -2.9, u) - v * 0.4, lerpf(3.0, 1.55, u * u) + v * 0.95 * torn * sin(u * PI * 0.9 + 0.2), 0.0)
			var b: float = lerpf(-0.9, 0.5, u) + PI
			return Vector3(-1.3 + cos(b) * v * 1.45 * torn, 0.0 - sin(b) * v * 1.2 - 0.35 * v, 2.0 + 0.3 * v), 1, kit, 0.5)
	# Angry eyes under heavy brows.
	_fish_eye(kit, Vector3(1.25, 1.55, 1.72), 0.42, Color("ffe24a"))
	kit.blob(Vector3(1.2, 1.98, 1.72), Vector3(0.62, 0.2, 0.4), _c("353c4e"), 0.3, 2.0)
	# The lamp on its rod.
	var rod: PackedVector3Array = Kit.curve(Vector3(0.6, 2.85, 0.2), Vector3(1.6, 5.4, 0.4), Vector3(3.6, 3.5, 0.6), 30)
	kit.tube(rod, Kit.taper(0.13, 0.05, 30), 12, _c("3a4254"), 0.2, Vector2(6.0, 4.0))
	kit.blob(rod[30], Vector3.ONE * 0.36, _c("d8fff0") * 1.6, 0.0, 1.0, 30)


## Long uneven teeth around an oval. They grow up (1) or down (-1).
func _teeth(kit: Kit, center: Vector3, radii: Vector3, up: float) -> void:
	for tooth: int in 30:
		var a: float = lerpf(-1.3, 1.75, tooth / 29.0) + kit.rng.randf_range(-0.04, 0.04)
		var foot: Vector3 = center + Vector3(cos(a) * radii.x, cos(a) * radii.y, sin(a) * radii.z)
		var long: float = kit.rng.randf_range(0.5, 1.25) * (1.0 if tooth % 2 == 0 else 0.6)
		var way := Vector3(cos(a) * -0.12, up, sin(a) * -0.05)
		var tip: Vector3 = foot + way * long
		kit.tube(Kit.curve(foot - way * 0.12, foot.lerp(tip, 0.5) + Vector3(cos(a), 0.0, sin(a)) * 0.12, tip, 8), Kit.taper(0.13, 0.008, 8, 0.8), 10, _c("efe6c8"), 0.05)
