@warning_ignore_start("unsafe_call_argument", "integer_division", "shadowed_variable", "unused_parameter", "shadowed_variable_base_class")
extends "res://tools/art/sea_models.gd"
## Land far away, islands in the sky, planets, and the walking oak.


## Soft hills with meadows and small woods. Their left and right ends meet.
func hills(kit: Kit, _index: int) -> void:
	var width: float = 20.48
	var calm := FastNoiseLite.new()
	calm.seed = 8
	calm.frequency = 1.0
	calm.fractal_type = FastNoiseLite.FRACTAL_NONE
	var height := func(x: float, z: float) -> float:
		var angle: float = x / width * TAU
		var c := Vector3(cos(angle) * 3.26, sin(angle) * 3.26, z)
		var y: float = 1.25 + 1.35 * calm.get_noise_3dv(c * 0.24) + 0.5 * calm.get_noise_3dv(c * 0.6) + 0.1 * calm.get_noise_3dv(c * 1.9)
		return y * smoothstep(5.0, 0.4, absf(z)) * 1.15 - 0.2
	kit.surface(700, 150, func(u: float, v: float) -> Vector3:
		var x: float = (0.5 - u) * width * 1.02
		var z: float = lerpf(4.8, -1.0, v)
		return Vector3(x, height.call(x, z), z),
		func(_u: float, _v: float, at: Vector3) -> Color:
			var patch: float = calm.get_noise_3d(at.x * 0.9, at.z * 1.3, 3.0)
			return Color(1.0 - 0.5 * smoothstep(0.15, 0.3, patch), 1.0 + 0.25 * patch, 0.0, 0.2))
	for tree: int in 620:
		var x: float = kit.rng.randf_range(-0.5, 0.5) * width
		var z: float = kit.rng.randf_range(0.0, 4.2)
		var angle: float = x / width * TAU
		if calm.get_noise_3d(cos(angle) * 2.4, sin(angle) * 2.4, z * 0.5 + 7.0) < 0.06:
			continue
		var y: float = height.call(x, z)
		var size: float = kit.rng.randf_range(0.12, 0.23)
		for copy: float in ([0.0, -width, width] if absf(x) > width * 0.46 else [0.0]):
			kit.leaves(Vector3(x + copy, y + size * 0.8, z), Vector3(size, size * 1.15, size), 60, 0.085, Color(1.0, 0.72, 0.0, 0.0), 0.0, 0.8)


## A piece of land in the sky: rock below, a meadow and trees above.
func island(kit: Kit, index: int) -> void:
	var wide: float = [2.7, 2.2][index]
	var edge := func(turn: float) -> float:
		return wide * (1.0 + 0.16 * kit.noise.get_noise_2d(cos(turn * TAU) * 0.9 + 3.0, sin(turn * TAU) * 0.9 + index * 5.0) + 0.05 * sin(turn * TAU * 5.0))
	kit.surface(160, 110, func(u: float, v: float) -> Vector3:
		var way := Vector3(cos(u * TAU), 0.0, sin(u * TAU))
		var r: float = (edge.call(u) as float) * pow(1.0 - v, 0.62)
		var y: float = -v * 2.9
		var rough: float = 1.0 + 0.5 * kit.noise.get_noise_3d(way.x * 1.2, y * 0.7, way.z * 1.2) + 0.13 * kit.noise.get_noise_3d(way.x * 5.0, y * 2.6, way.z * 5.0)
		rough = lerpf(1.0, rough, smoothstep(0.0, 0.12, v))
		return Vector3(way.x * r * rough, 3.4 + y + 0.4 * kit.noise.get_noise_3d(way.x, way.z, 4.0) * v * 3.0, way.z * r * rough * 0.7),
		func(_u: float, v: float, at: Vector3) -> Color:
			return Color(smoothstep(0.1, 0.0, v), lerpf(1.0, 0.72, v) * (0.9 + 0.2 * sin(at.y * 9.0)), 0.0, 1.0))
	var top := func(x: float, z: float) -> float: return 3.42 + 0.3 * maxf(1.0 - (x * x + z * z * 2.0) / (wide * wide), 0.0) + 0.05 * kit.noise.get_noise_2d(x, z)
	kit.surface(120, 40, func(u: float, v: float) -> Vector3:
		var r: float = (edge.call(u) as float) * v * 1.03
		var at := Vector3(cos(u * TAU) * r, 0.0, sin(u * TAU) * r * 0.7)
		return Vector3(at.x, (top.call(at.x, at.z) as float) - 0.14 * smoothstep(0.93, 1.0, v), at.z),
		func(_u: float, v: float, at: Vector3) -> Color: return Color(1.0, 0.95 + 0.4 * kit.noise.get_noise_2d(at.x * 3.0, at.z * 3.0), 0.0, 0.4))
	for blade: int in 420:
		var angle: float = kit.rng.randf() * TAU
		var r: float = sqrt(kit.rng.randf()) * wide * 0.97
		var foot := Vector3(cos(angle) * r, 0.0, sin(angle) * r * 0.7)
		foot.y = top.call(foot.x, foot.z)
		_blade(kit, foot, Vector3(kit.rng.randfn() * 0.06, 0.0, 0.03), kit.rng.randf_range(0.1, 0.22), 0.04)
	for root: int in 16:
		var angle: float = kit.rng.randf_range(0.15, 0.85) * PI
		var from := Vector3(cos(angle) * wide * 0.95, 3.3, sin(angle) * wide * 0.66)
		kit.tube(Kit.curve(from, from + Vector3(0.0, -0.4, 0.1), from + Vector3(kit.rng.randfn() * 0.15, -kit.rng.randf_range(0.5, 1.3), 0.0), 8), Kit.taper(0.03, 0.008, 8), 5, Color(0.8, 0.8, 0.0, 0.0))
	_shrunk(kit, &"oak", index, Vector3.ONE * [0.42, 0.36][index], Vector3([-0.7, 0.5][index], 3.6, 0.0))
	_shrunk(kit, &"oak", 2, Vector3.ONE * 0.24, Vector3([1.1, -0.9][index], 3.55, 0.2))


## A gas giant with a ring, a rocky moon, and a world with seas and clouds.
func planet(kit: Kit, index: int) -> void:
	var radius: float = [1.45, 1.9, 2.0][index]
	var tilt := Basis(Vector3(0.0, 0.0, 1.0), -0.35) * Basis(Vector3(1.0, 0.0, 0.0), 0.32)
	kit.surface(220, 140, func(u: float, v: float) -> Vector3:
		var way := Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI))
		var r: float = radius
		if index == 1:
			for crater: int in 26:
				var spot := Vector3(sin(crater * 2.4) * cos(crater * 1.1), sin(crater * 1.7), absf(cos(crater * 2.4))).normalized()
				var size: float = 0.1 + 0.2 * fposmod(crater * 0.37, 1.0)
				var far: float = way.distance_to(spot) / size
				r -= 0.13 * size * radius * (exp(-far * far * 2.0) * 2.0 - exp(-pow(far - 1.0, 2.0) * 22.0))
			r += 0.03 * kit.noise.get_noise_3dv(way * 3.0)
		return tilt * way * r,
		func(u: float, v: float, at: Vector3) -> Color:
			var way: Vector3 = tilt.inverse() * at.normalized()
			match index:
				0:
					var swirl: float = way.y * 9.0 + 0.8 * kit.noise.get_noise_3d(way.x * 1.4, way.y * 6.0, way.z * 1.4)
					return Color(0.5 + 0.5 * sin(swirl * 2.0), 1.0 + 0.16 * sin(swirl * 5.3), 0.12 * (0.5 + 0.5 * sin(swirl)), 0.1)
				1:
					return Color(smoothstep(0.0, 0.3, kit.noise.get_noise_3dv(way * 1.2)), 0.95 + 0.4 * kit.noise.get_noise_3dv(way * 5.0), 0.0, 0.5)
			var land: float = smoothstep(0.02, 0.08, kit.noise.get_noise_3dv(way * 1.1))
			var cloud: float = smoothstep(0.08, 0.35, kit.noise.get_noise_3d(way.x * 1.6 + 5.0, way.y * 3.4, way.z * 1.6))
			return Color(land, lerpf(1.0, 1.4, cloud), cloud * 0.8, 0.1))
	if index == 0:
		kit.surface(200, 24, func(u: float, v: float) -> Vector3:
			var r: float = lerpf(1.32, 2.0, v) * radius * 0.86
			return tilt * Vector3(cos(u * TAU) * r, 0.0, sin(u * TAU) * r),
			func(_u: float, v: float, _at: Vector3) -> Color: return Color(0.25, 1.2 + 0.35 * sin(v * 40.0) * sin(v * 17.0), 0.35, 0.0))


## A drifting rock with crystals in it.
func asteroid(kit: Kit, index: int) -> void:
	kit.surface(120, 80, func(u: float, v: float) -> Vector3:
		var way := Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI))
		var r: float = 1.0
		for cut: int in 17:
			var face := Vector3(sin(cut * 2.4 + index), sin(cut * 1.3 + index * 2.0) * 0.9, cos(cut * 2.4 + index)).normalized()
			var toward: float = way.dot(face)
			if toward > 0.2:
				r = minf(r, 0.82 / toward)
		return way * Vector3(2.0, 1.15, 1.2) * r * (1.0 + 0.12 * kit.noise.get_noise_3dv(way * 3.0 + Vector3(index * 4.0, 0.0, 0.0))),
		func(_u: float, _v: float, at: Vector3) -> Color: return Color(0.0, 0.9 + 0.35 * kit.noise.get_noise_3dv(at * 3.0), 0.0, 1.0))
	for shard: int in 5:
		var first: int = kit.points.size()
		_shrunk(kit, &"crystal", shard % 3, Vector3(0.12, 0.22, 0.12), Vector3.ZERO)
		var turn: float = [-0.5, 0.25, 0.9, 2.6, -2.4][shard]
		for at: int in range(first, kit.points.size()):
			kit.points[at] = kit.points[at].rotated(Vector3(0.0, 0.0, 1.0), turn) + Vector3(-sin(turn) * 1.45, cos(turn) * 0.72, 0.55)


## An old oak that walks. Picture 0 has its mouth closed, picture 1 open.
func ogre(kit: Kit, index: int) -> void:
	var gape: float = float(index)
	var first: int = kit.points.size()
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	for step: int in 101:
		var t: float = step / 100.0
		path.append(Vector3(0.35 * sin(t * 2.6), t * 6.2 - 0.2, 0.0))
		radii.append(1.45 + 0.95 * exp(-t * 7.0) + 0.25 * sin(t * PI) + 0.35 * smoothstep(0.8, 1.0, t))
	kit.tube(path, radii, 260, Color.WHITE, 0.1, Vector2(26.0, 0.6))
	for at: int in range(first, kit.points.size()):
		var turn: float = float((at - first) % 261) / 260.0
		var here: Vector3 = kit.points[at]
		var out: Vector3 = kit.normals[at]
		var fold: float = 0.5 + 0.5 * cos(turn * TAU * 13.0 + 0.8 * sin(here.y * 1.1))
		var tint: Color = Color("33241a").lerp(Color("8a6a48"), 0.25 + 0.75 * fold * (0.75 + 0.5 * kit.noise.get_noise_3dv(here * 3.0)))
		tint = tint.lerp(Color("6f8a34"), smoothstep(0.05, 0.3, kit.noise.get_noise_3dv(here * 1.1) + 0.12 - here.y * 0.03) * 0.8)
		var push: float = -0.16 * (1.0 - fold)
		if here.z > 0.2:
			# The face looks to the right.
			for eye: Vector2 in [Vector2(-0.02, 4.15), Vector2(1.18, 4.25)]:
				var away: Vector2 = (Vector2(here.x, here.y) - eye).rotated(0.3 if eye.x < 0.5 else -0.3) / Vector2(0.46, 0.3)
				var hole: float = away.length()
				push += -0.75 * (1.0 - smoothstep(0.7, 1.05, hole)) + 0.32 * exp(-pow((hole - 1.35) * 2.6, 2.0)) * (1.6 if away.y > 0.0 else 0.6)
				if hole < 1.0:
					tint = Color("120806").lerp(Color("ffb02e"), (1.0 - smoothstep(0.0, 0.62, hole)) * 1.0)
			var mouth := Vector2(here.x - 0.62, here.y - lerpf(2.45, 2.2, gape))
			var wide: float = 1.12
			var high: float = lerpf(0.13, 0.85, gape) * (1.0 + 0.35 * sin(mouth.x * 11.0))
			var bend: float = 0.18 * mouth.x * mouth.x
			var inside: float = Vector2(mouth.x / wide, (mouth.y + bend) / high).length()
			push += -0.9 * (1.0 - smoothstep(0.75, 1.05, inside)) + 0.22 * exp(-pow((inside - 1.3) * 3.0, 2.0))
			if inside < 1.02:
				tint = Color("100604").lerp(Color("d2561e"), (1.0 - smoothstep(0.0, 0.8, inside)) * 0.8 * gape)
		kit.points[at] += out * push
		kit.colors[at] = tint.srgb_to_linear()
	# A broken branch as a nose, and teeth of splinters.
	kit.tube(Kit.curve(Vector3(0.62, 3.55, 1.45), Vector3(0.95, 3.5, 2.3), Vector3(1.35, 3.1, 2.6), 14), Kit.taper(0.36, 0.17, 14), 20, _c("7a5a3c"), 0.3, Vector2(9.0, 3.0))
	if index == 1:
		for tooth: int in 13:
			var x: float = -0.36 + tooth * 0.163
			for row: float in [1.0, -1.0]:
				var high: float = 0.72 * sqrt(maxf(1.0 - pow((x - 0.62) / 1.1, 2.0), 0.05))
				kit.tube(PackedVector3Array([Vector3(x, 2.2 + row * high, 1.42), Vector3(x + 0.03, 2.2 + row * high * 0.65, 1.5), Vector3(x + 0.05, 2.2 + row * high * 0.32, 1.48)]), PackedFloat32Array([0.085, 0.055, 0.006]), 7, _c("e0c48e"), 0.1)
	for root: int in 11:
		var angle: float = TAU * root / 11.0
		var foot := Vector3(cos(angle) * 3.3, -0.3, sin(angle) * 1.5)
		kit.tube(Kit.curve(Vector3(cos(angle) * 1.0, 1.1, sin(angle) * 0.9), Vector3(foot.x * 0.65, 0.95, foot.z * 0.6), foot, 14), Kit.taper(0.46, 0.08, 14), 14, _c("5a4230"), 0.35, Vector2(9.0, 1.0))
	# Arms that end in long fingers, and a wild crown.
	for arm: Vector4 in [Vector4(1.35, 3.7, 3.9, 4.9), Vector4(-1.3, 3.6, -3.7, 3.0)]:
		var hand := Vector3(arm.z, arm.w, 0.9)
		kit.tube(Kit.curve(Vector3(arm.x, arm.y, 0.4), Vector3((arm.x + arm.z) * 0.5, arm.y - 0.6, 0.9), hand, 18), Kit.taper(0.4, 0.17, 18), 16, _c("5f4631"), 0.35, Vector2(8.0, 1.4))
		for finger: int in 4:
			var spread: float = (finger - 1.5) * 0.5
			var way := Vector3(signf(arm.z) * cos(spread), sin(spread) + 0.15, 0.2).normalized()
			kit.tube(Kit.curve(hand, hand + way * 0.55 + Vector3(0.0, 0.25, 0.0), hand + way * 1.15 + Vector3(0.0, -0.25, 0.0), 10), Kit.taper(0.13, 0.015, 10), 8, _c("4e3a28"), 0.3, Vector2(6.0, 3.0))
	for branch: int in 9:
		var angle: float = lerpf(-1.25, 1.25, branch / 8.0)
		var first_point: int = kit.points.size()
		_grow_dead(kit, Vector3(0.35 + sin(angle) * 0.9, 5.8, 0.0), Vector3(sin(angle), cos(angle) + 0.15, 0.0), kit.rng.randf_range(0.9, 1.35), 0.3, 2)
		for at: int in range(first_point, kit.points.size()):
			kit.colors[at] = Color("4a3626").srgb_to_linear() * lerpf(0.6, 1.2, kit.colors[at].g)
	for puff: int in 15:
		var angle: float = lerpf(-1.5, 1.5, puff / 14.0)
		var center := Vector3(0.35 + sin(angle) * 2.5, 6.0 + cos(angle) * 1.9, -0.2)
		var before: int = kit.points.size()
		kit.leaves(center, Vector3(0.85, 0.62, 0.7), 620, 0.2, Color.WHITE, 0.2)
		for at: int in range(before, kit.points.size()):
			kit.colors[at] = Color("5a7a26").lerp(Color("b06a22"), clampf(kit.noise.get_noise_3dv(kit.points[at] * 0.6) * 2.0 + 0.3, 0.0, 1.0)).srgb_to_linear() * kit.colors[at].g


## The upper edge of the ground. Row 0 is grass that hangs over the edge, row 1 snow or sand. Both ends meet.
func turf(kit: Kit, index: int) -> void:
	var width: float = 5.12
	var line: float = 0.6
	var wave := func(x: float, size: float, shift: float) -> float:
		var angle: float = x / width * TAU
		return kit.noise.get_noise_3d(cos(angle) * size, sin(angle) * size, shift)
	kit.surface(500, 24, func(u: float, v: float) -> Vector3:
		var x: float = (0.5 - u) * width * 1.1
		var low: float = line - (0.2 if index == 0 else 0.26 + 0.2 * (wave.call(x, 2.2, 1.0) as float) + 0.12 * (wave.call(x, 7.0, 2.0) as float))
		var turn: float = v * PI * 0.5
		var lump: float = 0.03 * (wave.call(x, 5.0, 5.0 + v) as float)
		return Vector3(x, lerpf(line + 0.015, low, v * v) + lump * (1.0 - v), sin(turn) * 0.36 - 0.36 * smoothstep(0.85, 1.0, v)),
		func(_u: float, v: float, at: Vector3) -> Color:
			return Color(0.2 + 0.5 * (1.0 - v), (0.55 if index == 0 else lerpf(1.12, 0.8, v)) * (1.0 + 0.2 * (wave.call(at.x, 14.0, 3.0) as float)), 0.0, 0.4 if index == 1 else 0.0))
	if index == 1:
		return
	for blade: int in 2100:
		var x: float = kit.rng.randf_range(-0.5, 0.5) * width
		var hanging: bool = blade % 5 < 2
		var out := Vector3(kit.rng.randfn() * 0.045, 0.0, 0.05)
		var foot := Vector3(x, line - 0.02, kit.rng.randf_range(-0.1, 0.3))
		var light: float = kit.rng.randf_range(0.78, 1.12)
		for copy: float in ([0.0, width, -width] if absf(x) > width * 0.44 else [0.0]):
			if hanging:
				var from := Vector3(x + copy, line, 0.34)
				var tip: Vector3 = from + Vector3(out.x * 2.0, -kit.rng.randf_range(0.14, 0.42), 0.12)
				var path: PackedVector3Array = Kit.curve(from, from + Vector3(out.x, 0.05, 0.16), tip, 6)
				var first: int = kit.points.size()
				for step: int in 7:
					var t: float = step / 6.0
					for hand: float in [-1.0, 1.0]:
						kit.point(path[step] + Vector3(hand * 0.019 * (1.0 - t * t), 0.0, 0.0), Vector3(hand * 0.4, 0.4, 0.9), Color(1.0, light * lerpf(1.05, 0.62, t), 0.0, 0.0))
				for step: int in 6:
					var a: int = first + step * 2
					kit.quad(a, a + 1, a + 3, a + 2)
			else:
				_blade(kit, foot + Vector3(copy, 0.0, 0.0), out, kit.rng.randf_range(0.08, 0.3), 0.036, light)


## Sand in waves, with a few dry bushes. Both ends meet.
func dunes(kit: Kit, _index: int) -> void:
	var width: float = 20.48
	var height := func(x: float, z: float) -> float:
		var angle: float = x / width * TAU
		var y: float = 0.0
		for crest: int in 3:
			var shifted: float = fposmod((x + z * (0.5 + crest * 0.3)) / width * [3.0, 5.0, 8.0][crest] + crest * 0.37, 1.0)
			# Every dune climbs slowly and falls quickly.
			var slope: float = shifted / 0.72 if shifted < 0.72 else (1.0 - shifted) / 0.28
			y += smoothstep(0.0, 1.0, slope) * [1.1, 0.6, 0.25][crest]
		return (y + 0.3 * kit.noise.get_noise_3d(cos(angle) * 1.4, sin(angle) * 1.4, z * 0.3)) * smoothstep(5.2, 0.6, absf(z)) * 1.35 - 0.1
	kit.surface(900, 160, func(u: float, v: float) -> Vector3:
		var x: float = (0.5 - u) * width * 1.02
		var z: float = lerpf(4.8, -1.0, v)
		return Vector3(x, height.call(x, z), z),
		func(_u: float, _v: float, at: Vector3) -> Color: return Color(0.6, 1.0 + 0.06 * sin((at.x * 1.5 + at.y * 9.0 + at.z * 3.0) * 3.0), 0.0, 0.3))


## A slim tree that can fall. Exactly 3.6 high up to its crown, and as thick as the piece in the game.
func timber(kit: Kit, _index: int) -> void:
	var path: PackedVector3Array = Kit.curve(Vector3(0.0, -0.05, 0.0), Vector3(0.03, 1.8, 0.0), Vector3(0.0, 3.62, 0.0), 40)
	var radii: PackedFloat32Array = Kit.taper(0.235, 0.17, 40)
	radii[0] = 0.33
	radii[1] = 0.28
	var first: int = kit.points.size()
	kit.tube(path, radii, 40, WOOD, 0.22, Vector2(14.0, 0.9))
	for at: int in range(first, kit.points.size()):
		kit.colors[at].r = 0.8 * smoothstep(0.08, 0.3, kit.noise.get_noise_3dv(kit.points[at] * Vector3(2.4, 0.9, 2.4)) + 0.05)
	for branch: int in 7:
		var hand: float = 1.0 if branch % 2 == 0 else -1.0
		var from: Vector3 = path[14 + branch * 4]
		var to: Vector3 = from + Vector3(hand * lerpf(0.42, 0.62, branch / 6.0), 0.34, kit.rng.randf_range(-0.2, 0.3))
		kit.tube(Kit.curve(from, from.lerp(to, 0.6) - Vector3(0.0, 0.08, 0.0), to, 7), Kit.taper(0.07, 0.02, 7), 8, WOOD, 0.25)
		if branch > 2:
			kit.leaves(to, Vector3(0.3, 0.24, 0.28), 170, 0.13, LEAF)
	kit.leaves(Vector3(0.0, 3.5, 0.0), Vector3(0.72, 0.34, 0.5), 900, 0.14, LEAF)


## A piece of a trunk full of thorns, seen from its sawn end.
func log(kit: Kit, _index: int) -> void:
	kit.surface(120, 10, func(u: float, v: float) -> Vector3:
		var r: float = 0.44 * (1.0 + 0.05 * sin(u * TAU * 9.0) + 0.06 * kit.noise.get_noise_2d(cos(u * TAU) * 3.0, sin(u * TAU) * 3.0))
		return Vector3(cos(u * TAU) * r, sin(u * TAU) * r, 0.3 - v * 1.2),
		func(u: float, _v: float, _at: Vector3) -> Color: return Color(0.25 + 0.25 * sin(u * TAU * 3.0), 0.72 + 0.2 * sin(u * TAU * 27.0), 0.0, 1.0))
	kit.surface(90, 40, func(u: float, v: float) -> Vector3:
		var r: float = 0.42 * v * (1.0 + 0.04 * sin(u * TAU * 5.0))
		return Vector3(-cos(u * TAU) * r, sin(u * TAU) * r, 0.31 + 0.012 * sin(v * 70.0)),
		func(u: float, v: float, _at: Vector3) -> Color: return Color(0.0, (1.35 + 0.3 * sin(v * 62.0 + sin(u * TAU * 2.0))) * (0.75 if v > 0.92 else 1.0), 0.0, 0.3))
	for thorn: int in 14:
		var angle: float = TAU * thorn / 14.0
		var out := Vector3(cos(angle), sin(angle), 0.12).normalized()
		kit.tube(PackedVector3Array([out * 0.38, out * 0.52, out * 0.7]), PackedFloat32Array([0.085, 0.05, 0.004]), 9, Color(0.0, 1.15, 1.0, 0.0))
