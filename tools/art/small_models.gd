@warning_ignore_start("unsafe_call_argument", "integer_division", "shadowed_variable", "unused_parameter", "shadowed_variable_base_class")
extends "res://tools/art/models.gd"
## Small plants and stones that stand on the ground, and the ground itself.

const BLOOM := Color(0.0, 1.1, 1.0, 0.0)


func plant(kit: Kit, index: int) -> void:
	match index:
		0: _fern(kit)
		1: _bush(kit)
		2: _glowcaps(kit)
		3: _bellflowers(kit)
		4: _shrunk(kit, &"pine", 0, Vector3.ONE * 0.33)
		5: _shrunk(kit, &"crystal", 0, Vector3.ONE * 0.4)
		6: _boulders(kit)
		7: _daisies(kit)
		8: _shrunk(kit, &"deadwood", 0, Vector3.ONE * 0.42)
		9: _shrunk(kit, &"cactus", 0, Vector3.ONE * 0.58)
		10: _big_leaves(kit)
		11: _reeds(kit)
		12:
			_shrunk(kit, &"toadstool", 0, Vector3.ONE * 0.44, Vector3(-0.3, 0.0, 0.0))
			_shrunk(kit, &"toadstool", 1, Vector3.ONE * 0.26, Vector3(0.72, 0.0, 0.5))
		13: _stump(kit)
		14: _grass(kit)
		15: _sapling(kit)
		16: _tulips(kit)
		17: _sunflower(kit)
		18: _branch_coral(kit, Vector3(0.0, -0.1, 0.0), Vector3.UP, 0.62, 0.13, 0, Color(0.0, 1.05, 1.0, 0.4))
		19: _round_corals(kit)
		20: _seaweed(kit)
		21: _shells(kit)
		22: _shrunk(kit, &"palm", 0, Vector3.ONE * 0.4)
		23: _shrunk(kit, &"bamboo", 0, Vector3(0.62, 0.225, 0.62))


## Another model, only smaller.
func _shrunk(kit: Kit, model: StringName, index: int, scale: Vector3, at := Vector3.ZERO) -> void:
	var first: int = kit.points.size()
	call(model, kit, index)
	for point: int in range(first, kit.points.size()):
		kit.points[point] = kit.points[point] * scale + at


func _fern(kit: Kit) -> void:
	for frond: int in 19:
		var angle: float = TAU * frond / 19.0 + kit.rng.randf_range(-0.1, 0.1)
		var out := Vector3(cos(angle), 0.0, sin(angle) * 0.7)
		var reach: float = kit.rng.randf_range(0.75, 1.12)
		var rise: float = [1.55, 1.05, 0.62][frond % 3]
		var path: PackedVector3Array = Kit.curve(Vector3.ZERO, out * reach * 0.35 + Vector3(0.0, rise * 1.15, 0.0), out * reach + Vector3(0.0, rise * 0.6, 0.0), 30)
		kit.tube(path, Kit.taper(0.02, 0.004, 30), 5, Color(0.6, 0.8, 0.0, 0.0), 0.0)
		for step: int in range(4, 31):
			var way: Vector3 = (path[step] - path[step - 1]).normalized()
			var side: Vector3 = way.cross(Vector3(0.0, 1.0, 0.25)).normalized()
			var long: float = 0.34 * pow(sin((step - 3) / 28.0 * PI * 0.88 + 0.28), 0.8)
			for hand: float in [-1.0, 1.0]:
				var blade: Vector3 = (side * hand + way * 0.4 + Vector3(0.0, -0.25, 0.0)).normalized()
				var tint := Color(1.0, lerpf(0.5, 1.12, step / 30.0) * kit.rng.randf_range(0.88, 1.1) * (0.7 if out.z < -0.2 else 1.0), 0.0, 0.0)
				kit.leaf(path[step], blade, way, long, 0.055, (Vector3(0.0, 1.0, 0.6) + blade * 0.3).normalized(), tint, 0.4)


func _bush(kit: Kit) -> void:
	for part: int in 7:
		var x: float = (part - 3) * 0.27
		kit.leaves(Vector3(x, 0.45 + 0.42 * cos(x * 1.35) * kit.rng.randf_range(0.7, 1.1), kit.rng.randf_range(-0.2, 0.25)), Vector3(0.42, 0.44, 0.4), 620, 0.15, LEAF, 0.0, 0.55)
	for berry: int in 16:
		var angle: float = kit.rng.randf() * TAU
		var far: float = sqrt(kit.rng.randf())
		kit.blob(Vector3(cos(angle) * far * 0.95, 0.5 + sin(angle) * far * 0.4, 0.55 - far * 0.2), Vector3.ONE * 0.05, Color(0.0, 1.0, 1.0, 0.0), 0.0, 1.0, 10)


func _glowcaps(kit: Kit) -> void:
	for cap: int in 5:
		var tall: float = [1.75, 1.2, 0.85, 0.6, 1.05][cap]
		var foot := Vector3([-0.1, 0.42, -0.55, 0.78, -0.88][cap], -0.05, [0.0, 0.25, 0.3, 0.35, -0.2][cap])
		var top: Vector3 = foot + Vector3(foot.x * 0.25, tall, 0.0)
		var wide: float = 0.2 + tall * 0.17
		kit.tube(Kit.curve(foot, foot.lerp(top, 0.5) - Vector3(foot.x * 0.2, 0.0, 0.0), top, 14), Kit.taper(0.08, 0.04, 14), 14, Color(0.0, 1.2, 0.2, 0.2), 0.05)
		var profile := PackedVector2Array()
		for step: int in 11:
			var a: float = step / 10.0 * PI * 0.5
			profile.append(Vector2(sin(a) * wide, pow(cos(a), 0.8) * wide * 1.15))
		profile.append(Vector2(wide * 0.92, -0.04))
		kit.lathe(profile, top - Vector3(0.0, wide * 0.3, 0.0), 40, func(u: float, v: float, _at: Vector3) -> Color:
			return Color(0.0, lerpf(1.35, 0.85, v), lerpf(0.75, 1.0, 0.5 + 0.5 * sin(u * TAU * 16.0) * v), 0.0), 0.05)
		kit.surface(120, 4, func(u: float, v: float) -> Vector3:
			var r: float = lerpf(0.04, wide * 0.92, v)
			var fold: float = 0.02 if int(u * 120.0) % 2 == 0 else -0.02
			return top + Vector3(cos(u * TAU) * r, -wide * 0.3 - 0.03 + fold, sin(u * TAU) * r),
			func(_u: float, v: float, _at: Vector3) -> Color: return Color(0.0, 1.4 - 0.4 * v, 0.9, 0.0))


func _stem(kit: Kit, foot: Vector3, top: Vector3, bend: float, width: float = 0.028) -> PackedVector3Array:
	var path: PackedVector3Array = Kit.curve(foot, foot.lerp(top, 0.55) + Vector3(bend, 0.1, 0.0), top, 16)
	kit.tube(path, Kit.taper(width, width * 0.6, 16), 8, Color(1.0, 0.85, 0.0, 0.0), 0.0)
	return path


## A long leaf that bends over.
func _blade(kit: Kit, foot: Vector3, out: Vector3, tall: float, width: float, light: float = 1.0) -> void:
	var tip: Vector3 = foot + out + Vector3(0.0, tall, 0.0)
	var path: PackedVector3Array = Kit.curve(foot, foot + out * 0.2 + Vector3(0.0, tall * 0.9, 0.0), tip, 12)
	var side: Vector3 = Vector3(-out.z, 0.0, out.x).normalized().lerp(Vector3(1.0, 0.0, 0.0), 0.75).normalized()
	var first: int = kit.points.size()
	for step: int in 13:
		var t: float = step / 12.0
		var wide: float = width * sin(clampf(t * 0.86 + 0.14, 0.0, 1.0) * PI) * 0.5 + 0.002
		for hand: float in [-1.0, 0.0, 1.0]:
			kit.point(path[step] + side * hand * wide + Vector3(0.0, 0.0, -wide * 0.35 * absf(hand)), Vector3(hand * 0.45, 0.35, 0.9), Color(1.0, light * lerpf(0.5, 1.1, t) * (0.86 if hand == 0.0 else 1.0), 0.0, 0.0))
	for step: int in 12:
		var a: int = first + step * 3
		kit.quad(a, a + 1, a + 4, a + 3)
		kit.quad(a + 1, a + 2, a + 5, a + 4)


func _bellflowers(kit: Kit) -> void:
	for stem: int in 5:
		var foot := Vector3((stem - 2) * 0.2, -0.05, kit.rng.randf_range(-0.15, 0.25))
		var tall: float = [1.15, 1.6, 1.95, 1.45, 1.0][stem]
		var path: PackedVector3Array = _stem(kit, foot, foot + Vector3((stem - 2) * 0.28, tall, 0.0), 0.0)
		for bell: int in 4:
			var at: Vector3 = path[16 - bell * 3] + Vector3((0.12 if (bell + stem) % 2 == 0 else -0.12), -0.04, 0.08)
			var size: float = 0.14 + bell * 0.014
			kit.surface(40, 12, func(u: float, v: float) -> Vector3:
				var flare: float = sqrt(v) * 0.72 + 0.55 * pow(v, 5.0) * (1.0 + 0.35 * cos(u * TAU * 5.0))
				return at + Vector3(cos(u * TAU) * flare * size, -v * size * 1.75, sin(u * TAU) * flare * size),
				func(u: float, v: float, _at: Vector3) -> Color: return Color(0.0, lerpf(0.8, 1.2, v) * (1.0 - 0.12 * cos(u * TAU * 5.0)), 1.0, 0.0))
	for leaf: int in 9:
		_blade(kit, Vector3((leaf - 4) * 0.1, -0.05, 0.1), Vector3((leaf - 4) * 0.16, 0.0, 0.25), kit.rng.randf_range(0.45, 0.85), 0.13)


func _boulders(kit: Kit) -> void:
	for stone: int in 5:
		var at := Vector3([-0.35, 0.55, 0.05, -0.95, 1.0][stone], [0.42, 0.3, 0.14, 0.14, 0.1][stone], [-0.1, 0.0, 0.6, 0.3, 0.4][stone])
		var size: float = [0.72, 0.52, 0.27, 0.22, 0.17][stone]
		kit.surface(90, 60, func(u: float, v: float) -> Vector3:
			var way := Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI))
			var p: Vector3 = way * 0.9 + at * 7.0
			# Flat faces: the smallest of many cuts.
			var r: float = 1.0
			for cut: int in 13:
				var face := Vector3(sin(cut * 2.4 + stone) * cos(cut * 0.7), sin(cut * 1.3 + stone * 2.0) * 0.8, cos(cut * 2.4 + stone)).normalized()
				var toward: float = way.dot(face)
				if toward > 0.2:
					r = minf(r, 0.84 / toward)
			return at + way * Vector3(1.12, 0.8, 0.9) * size * r * (1.0 + 0.09 * kit.noise.get_noise_3dv(p * 2.2)),
			func(u: float, v: float, here: Vector3) -> Color:
				var moss: float = smoothstep(0.1, 0.45, kit.noise.get_noise_3dv(here * 2.4) + (here.y - at.y) / size * 0.42 - 0.1)
				return Color(moss, lerpf(0.88, 1.0, moss) * (1.0 + 0.3 * kit.noise.get_noise_3dv(here * 9.0)), 0.0, 1.0 - moss * 0.6))
	for leaf: int in 12:
		var x: float = kit.rng.randf_range(-1.1, 1.1)
		_blade(kit, Vector3(x, -0.05, 0.7), Vector3(kit.rng.randf_range(-0.15, 0.15), 0.0, 0.1), kit.rng.randf_range(0.18, 0.4), 0.05)


## Petals around a middle, seen half from the side.
func _flower(kit: Kit, at: Vector3, face: Vector3, size: float, petals: int, slim: float, heart: float) -> void:
	var side: Vector3 = face.cross(Vector3.UP).normalized()
	var up: Vector3 = side.cross(face).normalized()
	for ring: int in 2:
		for petal: int in petals:
			var angle: float = TAU * (petal + ring * 0.5) / petals
			var way: Vector3 = (side * cos(angle) + up * sin(angle) + face * (0.18 + ring * 0.2)).normalized()
			var wing: Vector3 = way.cross(face).normalized()
			kit.leaf(at + way * size * heart * 0.7, way, wing, size * (1.0 - ring * 0.14) * kit.rng.randf_range(0.92, 1.05), size * slim, (face + way * 0.35).normalized(), Color(0.0, 1.15 - ring * 0.1 + 0.1 * sin(angle), 1.0, 0.0), 0.2)
	kit.surface(30, 14, func(u: float, v: float) -> Vector3:
		var r: float = sin(v * PI * 0.5) * size * heart
		return at + (side * cos(u * TAU) + up * sin(u * TAU)) * r + face * (cos(v * PI * 0.5) * size * heart * 0.55 + 0.01),
		func(u: float, v: float, _here: Vector3) -> Color:
			return Color(0.0, (0.95 if (int(u * 30.0) + int(v * 14.0)) % 2 == 0 else 0.6) * lerpf(1.0, 0.7, v), 0.12, 0.0))


func _daisies(kit: Kit) -> void:
	for stem: int in 7:
		var foot := Vector3((stem - 3) * 0.17, -0.05, kit.rng.randf_range(-0.2, 0.3))
		var top: Vector3 = foot + Vector3((stem - 3) * 0.16, [0.8, 1.25, 1.0, 1.65, 1.15, 1.45, 0.75][stem], 0.0)
		_stem(kit, foot, top, 0.05, 0.02)
		_flower(kit, top, Vector3((stem - 3) * 0.14, 0.55, 0.85).normalized(), 0.25, 11, 0.32, 0.3)
	for leaf: int in 16:
		_blade(kit, Vector3(kit.rng.randf_range(-0.55, 0.55), -0.05, 0.2), Vector3(kit.rng.randf_range(-0.35, 0.35), 0.0, 0.2), kit.rng.randf_range(0.3, 0.7), 0.07)


func _big_leaves(kit: Kit) -> void:
	for leaf: int in 9:
		var hand: float = (leaf - 4) / 4.0
		var tall: float = lerpf(1.6, 0.6, absf(hand)) * kit.rng.randf_range(0.85, 1.1)
		var foot := Vector3(hand * 0.12, -0.05, -absf(hand) * 0.1)
		var heart: Vector3 = foot + Vector3(hand * 0.75, tall, 0.15 - 0.1 * (leaf % 2))
		_stem(kit, foot, heart, hand * -0.12, 0.035)
		var way := Vector3(hand * 0.95 + 0.12, -0.42 + 0.3 * (1.0 - absf(hand)), 0.35).normalized()
		var side: Vector3 = way.cross(Vector3(0.0, 0.45, 1.0)).normalized()
		var up: Vector3 = side.cross(way)
		if up.z < 0.0:
			up = -up
		var size: float = kit.rng.randf_range(0.62, 0.8)
		kit.surface(40, 40, func(u: float, v: float) -> Vector3:
			var across: float = u * 2.0 - 1.0
			var width: float = sin(pow(v, 0.62) * PI) * 0.5 * size
			var wave: float = 0.035 * cos(absf(across) * 4.0 - v * 34.0) * absf(across)
			return heart + way * (v * 1.15 - 0.16) * size + side * across * width + up * (0.16 * absf(across) * width * 2.0 - 0.25 * v * v * size + wave),
			func(u: float, v: float, _at: Vector3) -> Color:
				var across: float = absf(u * 2.0 - 1.0)
				var vein: float = maxf(1.0 - smoothstep(0.0, 0.06, across), 0.7 * smoothstep(0.86, 0.98, cos(across * 4.0 - v * 34.0)))
				return Color(1.0, 0.95 + 0.3 * vein, 0.0, 0.0))


func _reeds(kit: Kit) -> void:
	for blade: int in 26:
		_blade(kit, Vector3(kit.rng.randfn() * 0.26, -0.05, kit.rng.randf_range(-0.3, 0.3)), Vector3(kit.rng.randfn() * 0.35, 0.0, 0.1), kit.rng.randf_range(1.0, 2.0), 0.075, kit.rng.randf_range(0.8, 1.05))
	for cat: int in 4:
		var foot := Vector3((cat - 1.5) * 0.24, -0.05, 0.1)
		var top: Vector3 = foot + Vector3((cat - 1.5) * 0.2, [1.9, 2.3, 2.05, 1.7][cat], 0.0)
		_stem(kit, foot, top, 0.0, 0.02)
		kit.tube(PackedVector3Array([top + Vector3(0.0, -0.52, 0.0), top + Vector3(0.0, -0.49, 0.0), top + Vector3(0.0, -0.15, 0.0), top + Vector3(0.0, -0.11, 0.0)]), PackedFloat32Array([0.01, 0.062, 0.062, 0.01]), 16, Color(0.0, 0.75, 0.0, 1.0), 0.05)


func _stump(kit: Kit) -> void:
	var first: int = kit.points.size()
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	for step: int in 31:
		var t: float = step / 30.0
		path.append(Vector3(0.0, t * 1.0 - 0.1, 0.0))
		radii.append(0.6 + 0.35 * exp(-t * 6.0))
	kit.tube(path, radii, 90, WOOD, 0.16, Vector2(24.0, 0.8))
	for at: int in range(first, kit.points.size()):
		var turn: float = float((at - first) % 91) / 90.0
		var fold: float = 0.5 + 0.5 * cos(turn * TAU * 6.0)
		kit.points[at] -= kit.normals[at] * 0.13 * (1.0 - fold) * exp(-kit.points[at].y * 1.6)
		kit.colors[at].g *= lerpf(0.6, 1.0, fold)
		kit.colors[at].r = 0.9 * smoothstep(0.05, 0.3, kit.noise.get_noise_3dv(kit.points[at] * 1.7) + 0.25 - kit.points[at].y * 0.35)
	# The cut with its rings, tilted towards the eye.
	kit.surface(60, 30, func(u: float, v: float) -> Vector3:
		var r: float = v * 0.6 * (1.0 + 0.04 * sin(u * TAU * 5.0))
		return Vector3(cos(u * TAU) * r, 0.9 - 0.17 * sin(u * TAU) * r + 0.02 * sin(v * 60.0), sin(u * TAU) * r),
		func(_u: float, v: float, _at: Vector3) -> Color: return Color(0.0, (1.5 + 0.25 * sin(v * 66.0)) if v < 0.93 else 0.7, 0.0, 0.3))
	for blade: int in 14:
		_blade(kit, Vector3(kit.rng.randf_range(-1.0, 1.0), -0.05, 0.75), Vector3(kit.rng.randf_range(-0.15, 0.15), 0.0, 0.1), kit.rng.randf_range(0.2, 0.45), 0.055)
	_shrunk(kit, &"toadstool", 1, Vector3.ONE * 0.13, Vector3(0.78, 0.0, 0.6))


func _grass(kit: Kit) -> void:
	for blade: int in 70:
		var x: float = clampf(kit.rng.randfn() * 0.33, -0.62, 0.62)
		_blade(kit, Vector3(x, -0.05, kit.rng.randf_range(-0.3, 0.4)), Vector3(x * 0.7 + kit.rng.randfn() * 0.18, 0.0, 0.12), kit.rng.randf_range(0.4, 1.15), 0.06, kit.rng.randf_range(0.75, 1.08))


func _sapling(kit: Kit) -> void:
	var path: PackedVector3Array = Kit.curve(Vector3(0.0, -0.1, 0.0), Vector3(-0.12, 0.7, 0.0), Vector3(0.1, 1.5, 0.0), 14)
	kit.tube(path, Kit.taper(0.075, 0.03, 14), 12, WOOD, 0.25, Vector2(5.0, 1.0))
	for branch: int in 7:
		var angle: float = branch * 2.4
		var from: Vector3 = path[8 + branch % 6]
		var to: Vector3 = from + Vector3(cos(angle) * 0.5, 0.42, sin(angle) * 0.35)
		kit.tube(Kit.curve(from, from.lerp(to, 0.5), to, 5), Kit.taper(0.03, 0.01, 5), 6, WOOD)
		kit.leaves(to, Vector3(0.36, 0.3, 0.32), 210, 0.16, LEAF)


func _tulips(kit: Kit) -> void:
	for stem: int in 5:
		var foot := Vector3((stem - 2) * 0.23, -0.05, kit.rng.randf_range(-0.1, 0.25))
		var top: Vector3 = foot + Vector3((stem - 2) * 0.13, [1.05, 1.4, 1.75, 1.25, 1.5][stem], 0.0)
		_stem(kit, foot, top, 0.0, 0.03)
		for petal: int in 6:
			var angle: float = TAU * petal / 6.0 + stem
			var out := Vector3(cos(angle), 0.0, sin(angle))
			var side := Vector3(-out.z, 0.0, out.x)
			kit.surface(12, 14, func(u: float, v: float) -> Vector3:
				var across: float = u * 2.0 - 1.0
				var wide: float = 0.15 * sin(clampf(v * 0.93 + 0.07, 0.0, 1.0) * PI * 0.93)
				var r: float = 0.165 * sin(clampf(v * 1.15, 0.0, 1.0) * PI * 0.62) * (1.0 - 0.25 * across * across)
				return top + out * r + side * across * wide + Vector3(0.0, v * 0.44, 0.0),
				func(u: float, v: float, _at: Vector3) -> Color: return Color(0.0, lerpf(0.72, 1.15, v) * (0.92 + 0.08 * cos(u * 40.0)), 1.0, 0.0))
		for hand: float in [-1.0, 1.0]:
			_blade(kit, foot, Vector3(hand * 0.3, 0.0, 0.15), kit.rng.randf_range(0.6, 0.95), 0.17)


func _sunflower(kit: Kit) -> void:
	var top := Vector3(0.12, 1.85, 0.0)
	var path: PackedVector3Array = _stem(kit, Vector3(0.0, -0.05, 0.0), top, -0.1, 0.05)
	_flower(kit, top + Vector3(0.0, 0.0, 0.08), Vector3(0.18, 0.12, 1.0).normalized(), 0.42, 17, 0.3, 0.52)
	for leaf: int in 5:
		var hand: float = 1.0 if leaf % 2 == 0 else -1.0
		var from: Vector3 = path[3 + leaf * 2]
		var way := Vector3(hand, 0.25, 0.4).normalized()
		kit.surface(16, 16, func(u: float, v: float) -> Vector3:
			var across: float = u * 2.0 - 1.0
			return from + way * v * 0.66 + Vector3(0.0, across * 0.2 * sin(pow(v, 0.7) * PI) - 0.22 * v * v, 0.06 * absf(across)),
			func(u: float, v: float, _at: Vector3) -> Color: return Color(1.0, 0.9 + 0.25 * (1.0 - smoothstep(0.0, 0.1, absf(u * 2.0 - 1.0))), 0.0, 0.0))


## Branches that fork again and again, with pale tips.
func _branch_coral(kit: Kit, from: Vector3, way: Vector3, length: float, width: float, depth: int, color: Color) -> void:
	var to: Vector3 = from + way.normalized() * length
	var tint: Color = color
	kit.tube(Kit.curve(from, from.lerp(to, 0.5) + Vector3(kit.rng.randfn() * 0.03, 0.0, 0.0), to, 8), Kit.taper(width, width * 0.78, 8), 14, tint, 0.16, Vector2(12.0, 9.0))
	kit.blob(to, Vector3.ONE * width * 0.8, tint.lightened(0.35) if depth >= 3 else tint, 0.1, 3.0, 12)
	if depth >= 4:
		return
	for index: int in 3 if depth < 2 else 2:
		var spread: float = (index - 1.0) * 0.72 if depth < 2 else (index - 0.5) * 0.95
		var next: Vector3 = way.normalized().rotated(Vector3(0.0, 0.0, 1.0), spread + kit.rng.randf_range(-0.22, 0.22))
		next.z += kit.rng.randf_range(-0.55, 0.55)
		next.y = maxf(next.y, 0.12) + 0.18
		_branch_coral(kit, to, next, length * kit.rng.randf_range(0.62, 0.86), width * 0.76, depth + 1, color)


## A ball with winding grooves.
func _brain(kit: Kit, at: Vector3, size: Vector3, color: Color, dark: Color) -> void:
	var groove := func(way: Vector3) -> float:
		var n: float = kit.noise.get_noise_3dv(way * 1.3 + at) * 9.0 + kit.noise.get_noise_3dv(way * 2.6) * 3.0
		return 0.5 + 0.5 * sin(n * TAU * 0.62)
	kit.surface(220, 120, func(u: float, v: float) -> Vector3:
		var way := Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI))
		return at + way * size * (1.0 + 0.045 * (groove.call(way) as float)),
		func(u: float, v: float, _here: Vector3) -> Color:
			var way := Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI))
			return dark.lerp(color, smoothstep(0.1, 0.75, groove.call(way))))


## An open pipe with a rim.
func _pipe(kit: Kit, foot: Vector3, top: Vector3, width: float, color: Color, dark: Color) -> void:
	var path: PackedVector3Array = Kit.curve(foot, foot.lerp(top, 0.5) + Vector3((foot.x - top.x) * 0.25, 0.0, 0.0), top, 26)
	var radii := PackedFloat32Array()
	for step: int in 27:
		radii.append(width * (0.72 + 0.28 * step / 26.0 + 0.045 * sin(step * 1.7)))
	kit.tube(path, radii, 40, color, 0.12, Vector2(16.0, 5.0))
	kit.surface(40, 6, func(u: float, v: float) -> Vector3:
		var r: float = width * lerpf(1.03, 0.1, v)
		return top + Vector3(cos(u * TAU) * r, -v * 0.22 * width + 0.05 * width * sin(v * PI) - 0.28 * sin(u * TAU) * r, sin(u * TAU) * r),
		func(_u: float, v: float, _at: Vector3) -> Color: return color.lightened(0.25) if v < 0.22 else color.lerp(dark, smoothstep(0.2, 0.55, v)))


func _round_corals(kit: Kit) -> void:
	_brain(kit, Vector3(-0.35, 0.3, 0.0), Vector3(0.72, 0.62, 0.6), Color(0.0, 1.15, 1.0, 0.2), Color(0.0, 0.45, 0.8, 0.2))
	for pipe: int in 4:
		var x: float = 0.42 + pipe * 0.2
		_pipe(kit, Vector3(x * 0.85 + 0.05, -0.1, -0.1), Vector3(x + 0.05 * pipe, [1.5, 1.05, 1.3, 0.7][pipe], 0.1 * (pipe % 2)), 0.13, Color(1.0, 1.05, 0.0, 0.4), Color(1.0, 0.15, 0.0, 0.0))


func _seaweed(kit: Kit) -> void:
	for ribbon: int in 11:
		var foot := Vector3((ribbon - 5) * 0.12, -0.05, kit.rng.randf_range(-0.3, 0.3))
		var tall: float = kit.rng.randf_range(1.1, 2.35) * (1.0 - absf(ribbon - 5.0) * 0.05)
		var phase: float = kit.rng.randf() * TAU
		var hue: float = kit.rng.randf_range(0.8, 1.05)
		kit.surface(6, 60, func(u: float, v: float) -> Vector3:
			var wide: float = 0.075 * sin(clampf(v * 0.9 + 0.1, 0.0, 1.0) * PI) + 0.012
			var turn: float = 0.75 * sin(v * 5.0 + phase)
			var ruffle: float = 1.0 + 0.3 * sin(v * 42.0 + phase + (0.0 if u < 0.5 else 2.0))
			return foot + Vector3(0.17 * sin(v * 4.6 + phase) * v + (ribbon - 5) * 0.06 * v + (u - 0.5) * 2.0 * wide * cos(turn) * ruffle, v * tall, (u - 0.5) * 2.0 * wide * sin(turn)),
			func(u: float, v: float, _at: Vector3) -> Color: return Color(1.0, hue * lerpf(0.55, 1.15, v) * (0.82 if absf(u - 0.5) < 0.1 else 1.0), 0.0, 0.0))


func _shells(kit: Kit) -> void:
	# A scallop that leans on a stone, and a starfish.
	kit.blob(Vector3(-0.15, 0.1, -0.3), Vector3(0.9, 0.34, 0.5), Color(0.0, 0.85, 0.0, 1.0), 0.4, 1.4)
	kit.surface(140, 30, func(u: float, v: float) -> Vector3:
		var angle: float = lerpf(-1.25, 1.25, u)
		var rib: float = 0.5 + 0.5 * cos(u * TAU * 11.0)
		var r: float = v * 0.72 * (1.0 + 0.035 * rib)
		return Vector3(-0.4 + sin(angle) * r, 0.12 + cos(angle) * r * 0.95, 0.35 + 0.24 * sin(v * PI * 0.72) + 0.035 * rib * v),
		func(u: float, v: float, _at: Vector3) -> Color: return Color(0.0, lerpf(0.72, 1.2, 0.5 + 0.5 * cos(u * TAU * 11.0)) * (0.9 + 0.12 * sin(v * 26.0)), 1.0 - 0.4 * v, 0.0))
	kit.surface(100, 16, func(u: float, v: float) -> Vector3:
		var arm: float = pow(0.5 + 0.5 * cos(u * TAU * 5.0), 1.6)
		var r: float = v * lerpf(0.17, 0.5, arm)
		return Vector3(0.62 + sin(u * TAU) * r, 0.33 + cos(u * TAU) * r * 0.86, 0.35 + 0.1 * (1.0 - v) + 0.05 * sin(v * PI)),
		func(u: float, v: float, _at: Vector3) -> Color:
			return Color(1.0, 1.2 if (int(v * 14.0) % 2 == 0 and cos(u * TAU * 5.0) > 0.93) else 0.9, 0.0, 0.0))


## Noise that repeats after the size of the tile.
static func _tiled(noise: FastNoiseLite, at: Vector2, tile: Vector2, frequency: float, shift: float = 0.0) -> float:
	var p := Vector2(fposmod(at.x, tile.x), fposmod(at.y, tile.y))
	var share: Vector2 = p / tile
	var value: float = 0.0
	for x: int in 2:
		for y: int in 2:
			var spot: Vector2 = (p - Vector2(x, y) * tile) * frequency
			value += noise.get_noise_3d(spot.x, spot.y, shift) * (share.x if x == 1 else 1.0 - share.x) * (share.y if y == 1 else 1.0 - share.y)
	return value


## Earth with stones and roots, seen from the front. The picture repeats in both directions.
func earth(kit: Kit, _index: int) -> void:
	var tile := Vector2(5.12, 2.56)
	var stones: Array[Vector4] = []
	for index: int in 34:
		stones.append(Vector4(kit.rng.randf() * tile.x, kit.rng.randf() * tile.y, kit.rng.randf_range(0.06, 0.27) * (1.0 if index < 12 else 0.55), kit.rng.randf_range(-0.5, 0.5)))
	var relief := func(at: Vector2) -> Vector2:
		var height: float = _tiled(kit.noise, at, tile, 0.9) * 0.35 + _tiled(kit.noise, at, tile, 4.0, 3.0) * 0.12 + _tiled(kit.noise, at, tile, 14.0, 7.0) * 0.045
		var stone: float = 0.0
		for spot: Vector4 in stones:
			var away := Vector2(wrapf(at.x - spot.x, -tile.x * 0.5, tile.x * 0.5), wrapf(at.y - spot.y, -tile.y * 0.5, tile.y * 0.5)).rotated(spot.w)
			var angle: float = away.angle()
			var edge: float = spot.z * (1.0 + 0.12 * sin(angle * 3.0 + spot.x * 9.0) + 0.07 * sin(angle * 5.0 + spot.y * 9.0))
			var far: float = (away * Vector2(0.78, 1.15)).length() / edge
			if far < 1.0:
				var bulge: float = pow(1.0 - far * far, 0.42) * spot.z * 0.75
				if bulge > stone:
					stone = bulge
		if stone > 0.0:
			return Vector2(maxf(height * 0.4 + stone, height), 1.0)
		return Vector2(height, 0.0)
	_relief(kit, tile, relief, func(at: Vector2, here: Vector2) -> Color:
		var layer: float = 0.5 + 0.5 * sin(at.y / tile.y * TAU * 3.0 + 5.0 * _tiled(kit.noise, at, tile, 0.5, 11.0))
		var light: float = lerpf(0.86, 1.06, layer) * (1.0 + 0.5 * _tiled(kit.noise, at, tile, 20.0, 5.0))
		return Color(here.y, light * (1.12 if here.y > 0.5 else 1.0), 0.0, 1.0 - here.y * 0.3))


## A surface of heights that looks at the camera, with a margin so that shadows at the edges are right.
func _relief(kit: Kit, tile: Vector2, relief: Callable, tint: Callable) -> void:
	var margin: float = 0.4
	var steps := Vector2i(int((tile.x + margin * 2.0) * 80.0), int((tile.y + margin * 2.0) * 80.0))
	kit.surface(steps.x, steps.y, func(u: float, v: float) -> Vector3:
		var at := Vector2(lerpf(tile.x + margin, -margin, u), lerpf(-margin, tile.y + margin, v))
		return Vector3(at.x - tile.x * 0.5, at.y, (relief.call(at) as Vector2).x),
		func(_u: float, _v: float, here: Vector3) -> Color:
			var at := Vector2(here.x + tile.x * 0.5, here.y)
			return tint.call(at, relief.call(at)))


func bricks(kit: Kit, _index: int) -> void:
	_blocks(kit, Vector2(4.56, 2.8), Vector2i(6, 8), 0.026, 0.05, 0.05)


func planks(kit: Kit, _index: int) -> void:
	_blocks(kit, Vector2(3.8, 2.16), Vector2i(2, 6), 0.018, 0.02, 0.0)


## Stones or boards in rows, every second row moved by half a piece.
func _blocks(kit: Kit, tile: Vector2, count: Vector2i, gap: float, round_edge: float, rough: float) -> void:
	var cell: Vector2 = tile / Vector2(count)
	var is_wood: bool = rough == 0.0
	var find := func(at: Vector2) -> Vector4:
		var y: float = fposmod(at.y, tile.y)
		var row: int = mini(int(y / cell.y), count.y - 1)
		var x: float = fposmod(at.x + (cell.x * 0.5 if row % 2 == 1 else 0.0), tile.x)
		var column: int = mini(int(x / cell.x), count.x - 1)
		return Vector4(x - column * cell.x, y - row * cell.y, column, row)
	var relief := func(at: Vector2) -> Vector2:
		var part: Vector4 = find.call(at)
		var wobble: float = 0.014 * _tiled(kit.noise, at, tile, 5.0, 2.0)
		var edge: float = minf(minf(part.x, cell.x - part.x), minf(part.y, cell.y - part.y)) - gap + wobble
		if edge <= 0.0:
			return Vector2(-0.07, 0.0)
		var own: float = sin(part.z * 12.9 + part.w * 78.2) * 0.5 + 0.5
		var height: float = own * 0.05 + 0.02 + 0.05 * sqrt(clampf(edge / round_edge, 0.0, 1.0))
		if is_wood:
			height += 0.012 * sin((part.y + 0.05 * _tiled(kit.noise, at * Vector2(0.35, 1.0), tile, 3.0, own * 9.0)) * 95.0)
			for nail: float in [0.09, cell.x - 0.09]:
				height += 0.03 * (1.0 - smoothstep(0.02, 0.035, Vector2(part.x - nail, part.y - cell.y * 0.5).length()))
		else:
			height += rough * _tiled(kit.noise, at, tile, 9.0, own * 5.0) + rough * 0.6 * _tiled(kit.noise, at, tile, 24.0)
		return Vector2(height, own * 0.8 + 0.2)
	_relief(kit, tile, relief, func(at: Vector2, here: Vector2) -> Color:
		if here.y <= 0.0:
			return Color(0.0, 0.38, 0.0, 1.0)
		var light: float = lerpf(0.84, 1.08, here.y)
		if is_wood:
			var part: Vector4 = find.call(at)
			light *= 1.0 + 0.5 * _tiled(kit.noise, at * Vector2(0.4, 6.0), Vector2(tile.x * 0.4, tile.y * 6.0), 2.0, part.w)
			for nail: float in [0.09, cell.x - 0.09]:
				if Vector2(part.x - nail, part.y - cell.y * 0.5).length() < 0.034:
					light = 0.45
		return Color(here.y, light, 0.0, 0.8))
