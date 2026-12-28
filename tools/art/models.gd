@warning_ignore_start("unsafe_call_argument", "integer_division", "shadowed_variable", "unused_parameter")
extends RefCounted
## Everything that is modelled for the pictures of the game. One unit is a hundred pixels or so, and y points up.

const Kit = preload("res://tools/art/kit.gd")
const WOOD := Color(0.0, 0.9, 0.0, 1.0)
const LEAF := Color(1.0, 1.0, 0.0, 0.25)

## Picture -> what to model, how many variants, and how it is seen. The height is that of the visible part.
const PICTURES: Dictionary[String, Dictionary] = {
	"oaks": {model = "oak", count = 3, cell = Vector2i(808, 896), height = 6.4},
	"pines": {model = "pine", fits = "all", count = 3, cell = Vector2i(480, 960), height = 7.68},
	"palms": {model = "palm", count = 2, cell = Vector2i(960, 960), height = 6.4},
	"willows": {model = "willow", count = 2, cell = Vector2i(984, 896), height = 6.4},
	"acacias": {model = "acacia", count = 2, cell = Vector2i(1332, 920), height = 5.76},
	"blossoms": {model = "blossom", count = 2, cell = Vector2i(704, 640), height = 6.4},
	"bamboo": {model = "bamboo", fits = "sides", count = 2, cell = Vector2i(544, 1740), height = 10.24},
	"cacti": {model = "cactus", count = 3, cell = Vector2i(368, 516), height = 4.48},
	"deadwood": {model = "deadwood", count = 2, cell = Vector2i(576, 640), height = 6.4},
	"trunks": {model = "trunk", count = 2, cell = Vector2i(920, 2048), height = 12.8},
	"toadstools": {model = "toadstool", count = 3, cell = Vector2i(604, 776), height = 5.76, tilt = -0.12, gloss = 0.5, roughness = 0.45},
	"spires": {model = "spire", count = 3, cell = Vector2i(628, 984), height = 7.04, gloss = 0.2, roughness = 0.85},
	"crystals": {model = "crystal", fits = "all", count = 3, cell = Vector2i(448, 576), height = 5.76, gloss = 0.9, roughness = 0.12, shine_through = 0.8},
	"mountains": {model = "mountain", count = 1, cell = Vector2i(2764, 692), height = 5.12, roughness = 0.95, gloss = 0.1, tilt = 0.1},
	"hills": {model = "hills", count = 1, cell = Vector2i(2356, 440), height = 3.84, roughness = 0.95, gloss = 0.05, tilt = 0.12},
	"dunes": {model = "dunes", count = 1, cell = Vector2i(2356, 440), height = 3.84, roughness = 0.95, gloss = 0.05, tilt = 0.12},
	"turf": {model = "turf", count = 2, columns = 1, cell = Vector2i(640, 120), height = 0.96, gloss = 0.1},
	"springcap": {model = "toadstool", first = 3, count = 1, cell = Vector2i(448, 256), height = 2.56, tilt = -0.1, gloss = 0.55, roughness = 0.35},
	"timber": {model = "timber", count = 1, cell = Vector2i(192, 400), height = 4.0},
	"log": {model = "log", count = 1, cell = Vector2i(160, 160), height = 1.6, middle = 0.0},
	"islands": {model = "island", count = 2, cell = Vector2i(768, 768), height = 6.4, tilt = 0.1},
	"planets": {model = "planet", count = 3, cell = Vector2i(512, 512), height = 5.12, middle = 0.0, ambient = 0.12},
	"asteroids": {model = "asteroid", count = 2, cell = Vector2i(512, 384), height = 3.84, middle = 0.0, gloss = 0.4},
	"clouds": {model = "cloud", count = 3, cell = Vector2i(928, 464), height = 3.2, middle = 0.5, ambient = 0.75, roughness = 1.0, gloss = 0.0},
	"plants": {model = "plant", fits = "all", count = 24, columns = 8, cell = Vector2i(256, 256), height = 2.56, middle = 0.47},
	"fish": {model = "fish", count = 8, columns = 2, cell = Vector2i(384, 224), height = 2.24, middle = 0.0, tinted = false, gloss = 0.32, roughness = 0.5},
	"beasts": {model = "beast", count = 7, columns = 2, cell = Vector2i(640, 320), height = 3.2, middle = 0.0, tinted = false, gloss = 0.6, roughness = 0.38},
	"corals": {model = "coral", fits = "all", count = 8, columns = 4, cell = Vector2i(448, 448), height = 4.48, tinted = false, gloss = 0.35, roughness = 0.6},
	"angler": {model = "angler", count = 2, cell = Vector2i(960, 960), height = 9.6, middle = 0.0, tinted = false, gloss = 0.7, roughness = 0.4, ambient = 0.3},
	"earth": {model = "earth", count = 1, cell = Vector2i(512, 256), height = 2.56, roughness = 0.95, gloss = 0.1},
	"bricks": {model = "bricks", count = 1, cell = Vector2i(456, 280), height = 2.8, roughness = 0.9, gloss = 0.15},
	"planks": {model = "planks", count = 1, cell = Vector2i(380, 216), height = 2.16, roughness = 0.8, gloss = 0.2},
}


func oak(kit: Kit, index: int) -> void:
	var tall: float = [3.5, 3.1, 3.7][index]
	var lean: float = [0.25, -0.35, 0.1][index]
	var crown := Vector3(lean, tall, 0.0)
	var trunk: PackedVector3Array = Kit.curve(Vector3(0.0, -0.1, 0.0), Vector3(-lean * 0.7, tall * 0.5, 0.0), crown, 18)
	var radii: PackedFloat32Array = Kit.taper(0.34, 0.15, 18, 0.7)
	radii[0] = 0.62
	radii[1] = 0.46
	kit.tube(trunk, radii, 22, WOOD, 0.34, Vector2(9.0, 0.8))
	for turn: int in 5:
		var angle: float = TAU * turn / 5.0 + 0.4
		var foot := Vector3(cos(angle) * 0.85, -0.12, sin(angle) * 0.5)
		kit.tube(Kit.curve(Vector3(0.0, 0.45, 0.0), Vector3(foot.x * 0.45, 0.1, foot.z * 0.45), foot, 8), Kit.taper(0.24, 0.05, 8), 10, WOOD, 0.25, Vector2(6.0, 1.0))
	for branch: int in 11:
		var share: float = kit.rng.randf_range(0.55, 1.0)
		var from: Vector3 = trunk[int(share * 18.0)]
		var angle: float = branch * 2.4 + kit.rng.randf_range(-0.3, 0.3)
		var reach: float = kit.rng.randf_range(1.0, 1.75) * (1.25 - share * 0.45)
		var to: Vector3 = from + Vector3(cos(angle) * reach, kit.rng.randf_range(0.45, 1.35) * (0.5 + share * 0.75), sin(angle) * reach * 0.75)
		kit.tube(Kit.curve(from, from.lerp(to, 0.5) + Vector3(0.0, -0.18, 0.0), to, 8), Kit.taper(0.13, 0.03, 8), 9, WOOD, 0.25, Vector2(5.0, 1.0))
		kit.leaves(to, Vector3(0.95, 0.66, 0.8) * kit.rng.randf_range(0.8, 1.15), 1500, 0.15, LEAF)
	kit.leaves(crown + Vector3(0.0, 1.0, 0.0), Vector3(1.25, 0.95, 1.0), 2600, 0.15, LEAF)


func toadstool(kit: Kit, index: int) -> void:
	var tall: float = [3.4, 2.7, 3.9, 1.05][index]
	var wide: float = [1.75, 1.95, 1.3, 2.05][index]
	var lean: float = [0.18, -0.2, 0.12, 0.0][index]
	var stem: PackedVector3Array = Kit.curve(Vector3(0.0, -0.1, 0.0), Vector3(-lean * 1.5, tall * 0.5, 0.0), Vector3(lean, tall, 0.0), 22)
	var radii := PackedFloat32Array()
	for step: int in 23:
		var t: float = step / 22.0
		radii.append(lerpf(0.5, 0.24, smoothstep(0.0, 0.75, t)) + 0.16 * exp(-t * 14.0) + 0.05 * smoothstep(0.9, 1.0, t))
	kit.tube(stem, radii, 36, Color(0.0, 1.25, 0.0, 0.5), 0.07, Vector2(16.0, 0.6))
	# A torn skirt around the stem.
	kit.surface(60, 6, func(u: float, v: float) -> Vector3:
		var fringe: float = 1.0 + 0.16 * sin(u * TAU * 9.0) * v + 0.1 * sin(u * TAU * 23.0) * v
		var r: float = 0.27 + v * 0.3
		return Vector3(lean * 0.72 + cos(u * TAU) * r, tall * 0.72 - v * v * 0.42 * fringe, sin(u * TAU) * r),
		func(_u: float, v: float, _at: Vector3) -> Color: return Color(0.0, 1.2 - v * 0.25, 0.0, 0.4))
	var top := Vector3(lean, tall - 0.1, 0.0)
	var dome: float = wide * [0.86, 0.6, 1.05, 0.68][index]
	var cap := PackedVector2Array()
	for step: int in 15:
		var a: float = step / 14.0 * PI * 0.5
		cap.append(Vector2(sin(a) * wide, cos(a) * dome))
	cap.append(Vector2(wide * 1.01, -0.07))
	cap.append(Vector2(wide * 0.95, -0.14))
	kit.lathe(cap, top, 72, func(_u: float, v: float, _at: Vector3) -> Color:
		return Color(1.0, lerpf(1.12, 0.72, smoothstep(0.45, 1.0, v)), 0.0, 0.3), 0.045)
	# Gills below the cap. They glow in dark worlds.
	kit.surface(420, 8, func(u: float, v: float) -> Vector3:
		var r: float = lerpf(0.22, wide * 0.95, v)
		var fold: float = (0.05 if int(u * 420.0) % 2 == 0 else -0.05) * smoothstep(0.0, 0.3, v)
		return top + Vector3(cos(u * TAU) * r, -0.12 - (1.0 - v) * 0.28 + fold, sin(u * TAU) * r),
		func(u: float, v: float, _at: Vector3) -> Color: return Color(0.0, 1.1 if int(u * 420.0) % 2 == 0 else 0.55, 0.75 * (1.0 - v * 0.4), 0.0))
	# Warts, flat pieces of an old skin.
	for spot: int in 26:
		var u: float = spot * 0.381966 * TAU
		var a: float = sqrt((spot + 0.7) / 26.0) * 1.36
		var way := Vector3(sin(a) * cos(u), cos(a), sin(a) * sin(u))
		var at: Vector3 = top + way * Vector3(wide, dome, wide) * 0.985
		var size: float = kit.rng.randf_range(0.09, 0.19) * wide * 0.62
		var up: Vector3 = (way / Vector3(wide, dome, wide)).normalized()
		var side: Vector3 = up.cross(Vector3(0.0, 0.0, 1.0)).normalized()
		var other: Vector3 = up.cross(side)
		kit.surface(18, 6, func(p: float, q: float) -> Vector3:
			var edge: float = size * (1.0 + 0.22 * sin(p * TAU * 3.0 + spot) + 0.1 * sin(p * TAU * 7.0))
			return at + (side * cos(p * TAU) + other * sin(p * TAU)) * edge * sin(q * PI * 0.5) + up * 0.075 * cos(q * PI * 0.5),
			func(_p: float, _q: float, _at: Vector3) -> Color: return Color(0.0, 1.45, 0.8, 0.5))


## Four kinds from the sea: a clownfish, a blue tang, a yellow butterfly fish and a slim silver one. Four from lakes: a
## trout, a perch, a carp and a roach.
func fish(kit: Kit, index: int) -> void:
	var long: float = [1.45, 1.35, 1.15, 1.6, 1.6, 1.4, 1.5, 1.45][index]
	var high: float = [0.52, 0.66, 0.8, 0.3, 0.4, 0.56, 0.55, 0.52][index]
	var thick: float = [0.27, 0.2, 0.15, 0.2, 0.24, 0.24, 0.3, 0.2][index]
	var half := func(t: float) -> float:
		# From the mouth (0) to the root of the tail (1).
		return pow(sin(pow(t, 0.7) * PI * 0.93 + 0.035), 0.92) * (1.0 - 0.1 * t) + 0.02
	var tint := func(t: float, h: float) -> Color:
		return _fish_color(index, t, h, kit)
	kit.surface(64, 110, func(u: float, v: float) -> Vector3:
		var t: float = clampf(v, 0.0, 1.0)
		var r: float = half.call(t)
		var y: float = -cos(u * TAU)
		return Vector3(long * (0.95 - t * 1.75), y * high * r + 0.03 * sin(t * 3.0), sin(u * TAU) * thick * r),
		func(u: float, v: float, _at: Vector3) -> Color:
			var color: Color = tint.call(v, -cos(u * TAU))
			# Scales: rows of small arcs with a darker rim.
			if v > 0.27:
				var row: float = v * 34.0
				var place: float = u * 46.0 + (0.5 if int(row) % 2 == 0 else 0.0)
				var arc: float = Vector2(fposmod(place, 1.0) - 0.5, fposmod(row, 1.0) - 0.15).length()
				color = color.darkened(0.2 * smoothstep(0.42, 0.62, arc)) if arc < 0.75 else color
				color = color.lightened(0.1 * (1.0 - smoothstep(0.0, 0.4, arc)))
			# The mouth, and the edge of the gills.
			color = color.darkened(0.75 * exp(-pow((-cos(u * TAU) + 0.22) * 16.0, 2.0)) * (1.0 - smoothstep(0.035, 0.075, v)))
			return color.darkened(0.45 * exp(-pow((v - 0.255 - 0.03 * cos(u * TAU * 2.0)) * 70.0, 2.0))))
	var root := Vector3(long * -0.72, 0.0, 0.0)
	var fork: float = [0.12, 0.5, 0.15, 0.55, 0.2, 0.35, 0.42, 0.5][index]
	var tail: float = [0.52, 0.6, 0.42, 0.52, 0.5, 0.48, 0.6, 0.55][index]
	_fin(kit, func(u: float, v: float) -> Vector3:
		var spread: float = (u - 0.5) * 2.0
		var length: float = tail * (1.0 - fork * (1.0 - absf(spread)))
		return root + Vector3(-v * length, spread * (0.08 + v * high * [0.72, 0.8, 0.5, 1.1, 0.95, 0.7, 0.85, 0.85][index]), 0.03 * sin(v * 5.0 + u * 3.0)), index, kit, 1.0)
	var back: float = [0.24, 0.2, 0.3, 0.16, 0.15, 0.34, 0.26, 0.2][index]
	for side: float in [1.0, -1.0]:
		var from: float = 0.26 if side > 0.0 else 0.52
		var to: float = 0.93
		_fin(kit, func(u: float, v: float) -> Vector3:
			var t: float = lerpf(from, to, u)
			var r: float = half.call(t)
			var rise: float = back * pow(sin(clampf(u, 0.0, 1.0) * PI * 0.92 + 0.12), 0.6) * (1.0 + 0.03 * sin(u * 40.0) * v)
			return Vector3(long * (0.95 - t * 1.75) - v * 0.17, side * (high * r * 0.93 + v * rise) + 0.03 * sin(t * 3.0), 0.0), index, kit, 0.8)
	# The fin at the side and the one below.
	_fin(kit, func(u: float, v: float) -> Vector3:
		var a: float = lerpf(-0.75, 0.55, u) + PI
		return Vector3(long * 0.38, -high * 0.16, thick * 0.98) + Vector3(cos(a) * v * 0.42, -sin(a) * v * 0.36 - 0.1 * v, 0.1 * v), index, kit, 0.7)
	_fin(kit, func(u: float, v: float) -> Vector3:
		return Vector3(long * (0.3 - u * 0.16) - v * 0.2, -high * 0.82 - v * 0.26 * (1.0 - u * 0.4), thick * 0.2), index, kit, 0.7)
	_fish_eye(kit, Vector3(long * 0.7, high * 0.14, thick * [0.72, 0.62, 0.7, 0.74, 0.74, 0.72, 0.72, 0.7][index]), [0.082, 0.072, 0.076, 0.065, 0.065, 0.072, 0.065, 0.068][index],
			[Color("ff9a2a"), Color("f5e27a"), Color("fff3b0"), Color("e8f4ff"), Color("e8c46a"), Color("f0a83a"), Color("f2d08a"), Color("ff6a3a")][index])


func _fish_color(index: int, t: float, h: float, kit: Kit) -> Color:
	var color: Color
	match index:
		0:
			color = Color("ff6a14").lerp(Color("ffa53a"), smoothstep(0.1, -0.8, h))
			for band: Vector2 in [Vector2(0.28, 0.05), Vector2(0.56, 0.065), Vector2(0.9, 0.035)]:
				var away: float = absf(t - band.x - 0.035 * cos(h * 2.6))
				color = color.lerp(Color("1c0f12"), 1.0 - smoothstep(band.y + 0.012, band.y + 0.026, away))
				color = color.lerp(Color("fdf8ee"), 1.0 - smoothstep(band.y - 0.008, band.y + 0.006, away))
		1:
			color = Color("1f5fe0").lerp(Color("39a4f2"), smoothstep(0.3, -0.9, h))
			var swirl: float = absf(h - 0.35 - 0.22 * sin(t * 7.0))
			color = color.lerp(Color("0b1440"), (1.0 - smoothstep(0.13, 0.3, swirl)) * smoothstep(0.2, 0.3, t) * (1.0 - smoothstep(0.8, 0.95, t)))
			color = color.lerp(Color("ffd21f"), smoothstep(0.9, 0.97, t))
		2:
			color = Color("ffcf1a").lerp(Color("fff6cf"), smoothstep(0.0, -0.9, h))
			for band: Vector2 in [Vector2(0.17, 0.035), Vector2(0.88, 0.03)]:
				color = color.lerp(Color("231a18"), 1.0 - smoothstep(band.y, band.y + 0.014, absf(t - band.x)))
			color = color.darkened(0.16 * smoothstep(0.55, 0.95, sin((t * 1.1 + h * 0.3) * 60.0)))
			color = color.lerp(Color("1c2a52"), 1.0 - smoothstep(0.045, 0.06, Vector2(t - 0.74, (h - 0.45) * 0.14).length()))
		4:
			color = Color("5d6b3a").lerp(Color("c9a96a"), smoothstep(0.5, -0.2, h)).lerp(Color("f1e6c8"), smoothstep(-0.35, -0.85, h))
			color = color.lerp(Color("d9826a"), 0.5 * (1.0 - smoothstep(0.08, 0.24, absf(h + 0.02))))
			# Dark spots on the back and a few red ones on the side.
			var spot: float = kit.noise.get_noise_2d(t * 62.0, h * 17.0)
			color = color.lerp(Color("231f18"), smoothstep(0.24, 0.3, spot) * smoothstep(-0.25, 0.1, h) * smoothstep(0.12, 0.2, t))
			color = color.lerp(Color("c8402a"), smoothstep(0.34, 0.4, kit.noise.get_noise_2d(t * 50.0 + 90.0, h * 14.0)) * (1.0 - smoothstep(0.2, 0.4, absf(h))) * smoothstep(0.28, 0.32, t))
		5:
			color = Color("5c6e2c").lerp(Color("b9b04a"), smoothstep(0.7, -0.1, h)).lerp(Color("f6efd2"), smoothstep(-0.3, -0.85, h))
			for bar: int in 6:
				var place: float = 0.32 + bar * 0.105 + 0.02 * sin(h * 4.0 + bar)
				var width: float = 0.024 * smoothstep(-0.75, 0.6, h)
				color = color.lerp(Color("26301a"), 0.88 * (1.0 - smoothstep(width, width + 0.02, absf(t - place))) * smoothstep(-0.7, -0.35, h))
		6:
			color = Color("a8691f").lerp(Color("e2ab4c"), smoothstep(0.6, -0.3, h)).lerp(Color("f7e2ae"), smoothstep(-0.4, -0.9, h))
			color = color.darkened(0.14 * maxf(kit.noise.get_noise_2d(t * 14.0, h * 5.0), 0.0))
		7:
			color = Color("4f6b74").lerp(Color("cfdcdc"), smoothstep(0.75, 0.1, h)).lerp(Color("f7faf6"), smoothstep(-0.2, -0.8, h))
			color = color.lerp(Color("fff"), 0.3 * maxf(kit.noise.get_noise_2d(t * 26.0, h * 9.0), 0.0))
		_:
			color = Color("2f6f9a").lerp(Color("e9f3f7"), smoothstep(0.55, -0.25, h))
			color = color.lerp(Color("ffd24a"), 1.0 - smoothstep(0.05, 0.13, absf(h - 0.12)))
			color = color.lerp(Color("fff"), 0.25 * maxf(kit.noise.get_noise_2d(t * 30.0, h * 9.0), 0.0))
	return color.srgb_to_linear()


## A thin fin with rays. The function gives a point for (along the body, away from it).
func _fin(kit: Kit, place: Callable, index: int, _source: Kit, strength: float) -> void:
	var inner: Color = [Color("ff7a1e"), Color("1c46b0"), Color("ffc21a"), Color("9fc4d8"), Color("8a7a42"), Color("b85a2a"), Color("9a5a24"), Color("c8503a")][index]
	var outer: Color = [Color("2a1512"), Color("0d1a4a"), Color("fff0a0"), Color("dff2fa"), Color("c9b87a"), Color("e8542a"), Color("c9843a"), Color("f0826a")][index]
	if index == 1 and strength == 1.0:
		inner = Color("ffcf1f")
		outer = Color("ffe67a")
	kit.surface(90, 14, place, func(u: float, v: float, _at: Vector3) -> Color:
		# Fine rays, as a fin has them: many, and hardly darker than the skin between them.
		var ray: float = 0.5 + 0.5 * cos(u * TAU * 34.0)
		var color: Color = inner.lerp(outer, smoothstep(0.5, 0.98, v))
		return color.lightened(0.06 * ray * ray).darkened(0.08 * (1.0 - ray) + 0.1 * (1.0 - v)).srgb_to_linear())


func _fish_eye(kit: Kit, at: Vector3, size: float, iris: Color) -> void:
	kit.surface(28, 18, func(u: float, v: float) -> Vector3:
		return at + Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI) * 0.7) * size,
		func(_u: float, _v: float, here: Vector3) -> Color:
			var away: float = Vector2(here.x - at.x - size * 0.06, here.y - at.y).length() / size
			# A round dark pupil in a ring of colour that darkens outwards. The light on it comes from the gloss alone.
			var ring: Color = iris.darkened(0.25 + 0.45 * smoothstep(0.5, 0.82, away))
			var color: Color = Color("0c0a0e") if away < 0.44 else ring if away < 0.82 else Color("1a1518")
			return color.srgb_to_linear())


func pine(kit: Kit, index: int) -> void:
	var tall: float = [7.2, 6.3, 6.8][index]
	kit.tube(Kit.curve(Vector3(0.0, -0.1, 0.0), Vector3(0.05, tall * 0.5, 0.0), Vector3(0.0, tall, 0.0), 20), Kit.taper(0.24, 0.02, 20), 14, WOOD, 0.3, Vector2(8.0, 1.0))
	var rows: int = 25
	for row: int in rows:
		var share: float = float(row) / (rows - 1)
		var y: float = lerpf(tall * 0.13, tall * 0.985, pow(share, 0.86))
		var reach: float = lerpf(1.72, 0.1, pow(share, 0.92)) * kit.rng.randf_range(0.86, 1.1)
		var count: int = maxi(int(lerpf(15.0, 5.0, share)), 4)
		for branch: int in count:
			var angle: float = TAU * (branch + row * 0.37 + kit.rng.randf() * 0.5) / count
			var out := Vector3(cos(angle), 0.0, sin(angle))
			var from := Vector3(0.0, y, 0.0)
			var to: Vector3 = from + out * reach + Vector3(0.0, -reach * 0.36, 0.0)
			var bend: Vector3 = from + out * reach * 0.55 + Vector3(0.0, reach * 0.02, 0.0)
			var path: PackedVector3Array = Kit.curve(from, bend, to, 7)
			kit.tube(path, Kit.taper(0.035, 0.008, 7), 5, WOOD, 0.0)
			for step: int in range(1, 8):
				for needle: int in 9:
					var at: Vector3 = path[step - 1].lerp(path[step], kit.rng.randf())
					var way: Vector3 = (out * 0.75 + Vector3(kit.rng.randfn() * 0.55, -0.42 + kit.rng.randfn() * 0.25, kit.rng.randfn() * 0.55)).normalized()
					# Snow lies on top, where the blue channel is.
					var tint := Color(1.0, lerpf(0.5, 1.08, step / 7.0) * kit.rng.randf_range(0.8, 1.15), 0.0, 0.0)
					kit.leaf(at, way, way.cross(Vector3.UP).normalized(), 0.3 * lerpf(1.0, 0.6, share), 0.07, (out + Vector3(0.0, 0.7, 0.3)).normalized(), tint, 0.25)
				if step > 1:
					var on: Vector3 = path[step] + Vector3(0.0, 0.045, 0.0)
					if kit.rng.randf() < 0.62:
						kit.blob(on + Vector3(kit.rng.randfn() * 0.05, 0.0, kit.rng.randfn() * 0.05), Vector3(0.15, 0.055, 0.13) * lerpf(1.0, 0.6, share) * kit.rng.randf_range(0.7, 1.2), Color(0.0, 1.15, 1.0, 0.0), 0.5, 5.0, 8)


func palm(kit: Kit, index: int) -> void:
	var tall: float = [4.7, 4.2][index]
	var lean: float = [0.75, -0.95][index]
	var top := Vector3(lean, tall, 0.0)
	var trunk: PackedVector3Array = Kit.curve(Vector3(-lean * 0.45, -0.1, 0.0), Vector3(-lean * 0.35, tall * 0.55, 0.0), top, 64)
	var radii := PackedFloat32Array()
	for step: int in 65:
		var t: float = step / 64.0
		radii.append(lerpf(0.24, 0.125, t) + 0.12 * exp(-t * 18.0) + (0.022 if step % 2 == 0 else -0.008))
	kit.tube(trunk, radii, 16, WOOD, 0.1, Vector2(8.0, 2.0))
	for nut: int in 5:
		var angle: float = TAU * nut / 5.0
		kit.blob(top + Vector3(cos(angle) * 0.22, -0.16, sin(angle) * 0.22), Vector3(0.15, 0.17, 0.15), Color(0.0, 0.65, 0.0, 0.6), 0.05)
	for frond: int in 17:
		var angle: float = TAU * frond / 17.0 + kit.rng.randf_range(-0.12, 0.12)
		var rise: float = [0.95, 0.35, 0.62][frond % 3]
		var reach: float = kit.rng.randf_range(1.85, 2.35)
		var out := Vector3(cos(angle), 0.0, sin(angle) * 0.85)
		var path: PackedVector3Array = Kit.curve(top, top + out * reach * 0.55 + Vector3(0.0, rise * 1.25, 0.0), top + out * reach + Vector3(0.0, rise - 1.25, 0.0), 30)
		kit.tube(path, Kit.taper(0.035, 0.008, 30), 5, Color(0.7, 0.9, 0.0, 0.1), 0.0)
		for step: int in range(3, 31):
			var way: Vector3 = (path[step] - path[step - 1]).normalized()
			var side: Vector3 = way.cross(Vector3.UP).normalized()
			var length: float = 0.75 * sin(step / 30.0 * PI * 0.86 + 0.32)
			for hand: float in [-1.0, 1.0]:
				var blade: Vector3 = (side * hand + way * 0.55 + Vector3(0.0, -0.55, 0.0)).normalized()
				var tint := Color(1.0, lerpf(0.62, 1.1, step / 30.0) * kit.rng.randf_range(0.85, 1.12) * (0.72 if out.z < -0.2 else 1.0), 0.0, 0.0)
				kit.leaf(path[step], blade, way, length, 0.085, (Vector3.UP + blade * 0.4 + Vector3(0.0, 0.0, 0.5)).normalized(), tint, 0.4)


func willow(kit: Kit, index: int) -> void:
	var tall: float = [3.9, 3.6][index]
	var lean: float = [0.3, -0.4][index]
	var crown := Vector3(lean, tall, 0.0)
	var trunk: PackedVector3Array = Kit.curve(Vector3(0.0, -0.1, 0.0), Vector3(-lean, tall * 0.5, 0.0), crown, 18)
	var radii: PackedFloat32Array = Kit.taper(0.42, 0.18, 18, 0.7)
	radii[0] = 0.72
	radii[1] = 0.54
	kit.tube(trunk, radii, 22, WOOD, 0.4, Vector2(9.0, 0.8))
	for branch: int in 15:
		var angle: float = branch * 2.4
		var reach: float = kit.rng.randf_range(0.8, 2.5)
		var to: Vector3 = crown + Vector3(cos(angle) * reach, kit.rng.randf_range(0.5, 1.5) * (1.3 - reach * 0.32), sin(angle) * reach * 0.6)
		kit.tube(Kit.curve(crown + Vector3(0.0, -0.5, 0.0), crown.lerp(to, 0.45) + Vector3(0.0, 0.6, 0.0), to, 9), Kit.taper(0.14, 0.03, 9), 9, WOOD, 0.2, Vector2(5.0, 1.0))
		kit.leaves(to, Vector3(0.7, 0.42, 0.5), 520, 0.15, LEAF, 0.8, 0.35)
		for strand: int in 13:
			var from: Vector3 = to + Vector3(kit.rng.randfn() * 0.42, kit.rng.randfn() * 0.14, kit.rng.randfn() * 0.32)
			var long: float = kit.rng.randf_range(1.3, 3.3)
			var swing: float = kit.rng.randf_range(-0.12, 0.12)
			var front: float = clampf(0.75 + from.z * 0.3, 0.45, 1.05)
			for leaf: int in int(long * 17.0):
				var y: float = leaf / 17.0
				var hand: float = 1.0 if leaf % 2 == 0 else -1.0
				var at: Vector3 = from + Vector3(swing * y + 0.05 * sin(y * 2.4 + strand), -y, 0.0)
				kit.leaf(at, Vector3(hand * 0.5, -1.0, 0.15).normalized(), Vector3(1.0, 0.35 * hand, 0.0).normalized(), 0.19, 0.06, Vector3(hand * 0.35, 0.5, 0.8), Color(1.0, front * kit.rng.randf_range(0.8, 1.12) * lerpf(1.05, 0.72, y / long), 0.0, 0.0), 0.3)


func acacia(kit: Kit, index: int) -> void:
	var fork := Vector3([0.2, -0.25][index], 1.9, 0.0)
	var radii: PackedFloat32Array = Kit.taper(0.3, 0.19, 14)
	radii[0] = 0.46
	kit.tube(Kit.curve(Vector3(0.0, -0.1, 0.0), Vector3(-fork.x, 1.0, 0.0), fork, 14), radii, 18, WOOD, 0.35, Vector2(8.0, 0.9))
	for branch: int in 9:
		var angle: float = branch * 2.4 + index
		var reach: float = lerpf(0.5, 2.9, branch / 8.0)
		var to: Vector3 = fork + Vector3(cos(angle) * reach, 2.5 - reach * 0.34 + kit.rng.randf_range(-0.12, 0.12), sin(angle) * reach * 0.5)
		kit.tube(Kit.curve(fork, fork.lerp(to, 0.5) + Vector3(cos(angle) * 0.25, -0.35, 0.0), to, 12), Kit.taper(0.13, 0.03, 12), 9, WOOD, 0.25, Vector2(5.0, 1.0))
		kit.leaves(to + Vector3(0.0, 0.16, 0.0), Vector3(1.15, 0.26, 0.7), 1700, 0.1, LEAF, 0.0, 0.5)


func blossom(kit: Kit, index: int) -> void:
	var lean: float = [0.45, -0.55][index]
	var crown := Vector3(lean, 2.5, 0.0)
	var radii: PackedFloat32Array = Kit.taper(0.3, 0.17, 16)
	radii[0] = 0.5
	kit.tube(Kit.curve(Vector3(0.0, -0.1, 0.0), Vector3(-lean * 1.3, 1.3, 0.0), crown, 16), radii, 18, WOOD, 0.4, Vector2(9.0, 0.9))
	for branch: int in 13:
		var angle: float = branch * 2.4 + 0.5
		var reach: float = kit.rng.randf_range(0.7, 2.2)
		var to: Vector3 = crown + Vector3(cos(angle) * reach, 2.4 - reach * 0.75 + kit.rng.randf_range(-0.3, 0.3), sin(angle) * reach * 0.6)
		var path: PackedVector3Array = Kit.curve(crown + Vector3(0.0, -0.3, 0.0), crown.lerp(to, 0.5) + Vector3(cos(angle) * 0.35, -0.2, 0.0), to, 12)
		kit.tube(path, Kit.taper(0.12, 0.025, 12), 9, WOOD, 0.3, Vector2(5.0, 1.0))
		for step: int in [7, 10, 12]:
			for puff: int in 2:
				var at: Vector3 = path[step] + Vector3(kit.rng.randfn() * 0.26, kit.rng.randfn() * 0.16 + 0.08, kit.rng.randfn() * 0.2)
				kit.leaves(at, Vector3(0.52, 0.36, 0.42) * kit.rng.randf_range(0.7, 1.15), 420, 0.085, Color(1.0, 1.12, 0.0, 0.1), 0.0, 0.85)


func bamboo(kit: Kit, index: int) -> void:
	for stalk: int in 3:
		var x: float = (stalk - 1) * 0.85 + kit.rng.randf_range(-0.2, 0.2)
		var z: float = kit.rng.randf_range(-0.6, 0.6)
		var width: float = kit.rng.randf_range(0.1, 0.17)
		var lean: float = kit.rng.randf_range(-0.5, 0.5)
		var path := PackedVector3Array()
		var radii := PackedFloat32Array()
		var joints: int = 13
		for step: int in joints * 6 + 1:
			var t: float = float(step) / (joints * 6)
			path.append(Vector3(x + lean * t * t, t * 10.6 - 0.1, z))
			radii.append(width * (1.0 - t * 0.35) * (1.2 if step % 6 == 0 else 0.93 if step % 6 == 1 or step % 6 == 5 else 1.0))
		kit.tube(path, radii, 16, Color(0.0, 1.05 - 0.12 * absf(z), 0.0, 0.25), 0.05, Vector2(3.0, 0.5))
		for joint: int in range(4, joints):
			if kit.rng.randf() < 0.72:
				var from: Vector3 = path[joint * 6]
				var hand: float = 1.0 if (joint + stalk + index) % 2 == 0 else -1.0
				var to: Vector3 = from + Vector3(hand * kit.rng.randf_range(0.5, 1.0), 0.38, kit.rng.randf_range(-0.2, 0.5))
				kit.tube(Kit.curve(from, from.lerp(to, 0.5) + Vector3(0.0, 0.2, 0.0), to, 6), Kit.taper(0.03, 0.01, 6), 5, WOOD, 0.0)
				for leaf: int in 26:
					var at: Vector3 = from.lerp(to, kit.rng.randf_range(0.3, 1.05)) + Vector3(0.0, 0.08, 0.0)
					var way := Vector3(hand * kit.rng.randf_range(0.1, 1.0), kit.rng.randf_range(-1.0, 0.25), kit.rng.randf_range(-0.4, 0.7)).normalized()
					kit.leaf(at, way, way.cross(Vector3(0.0, 0.2, 1.0)).normalized(), kit.rng.randf_range(0.36, 0.62), 0.085, Vector3(hand * 0.3, 0.7, 0.7), Color(1.0, kit.rng.randf_range(0.7, 1.15), 0.0, 0.0), 0.4)


func cactus(kit: Kit, index: int) -> void:
	_add_cactus(kit, Vector3.ZERO, [3.6, 3.1, 3.9][index], index)


func _add_cactus(kit: Kit, foot: Vector3, tall: float, index: int) -> void:
	var arm := func(path: PackedVector3Array, width: float) -> void:
		var steps: int = path.size() - 1
		var ribs: int = 13
		var lengths := PackedFloat32Array()
		for step: int in steps + 1:
			lengths.append(sqrt(maxf(1.0 - pow(maxf(step / float(steps) - 0.86, 0.0) / 0.14, 2.0), 0.0)) * width + 0.005)
		var first: int = kit.points.size()
		kit.tube(path, lengths, ribs * 6, Color(0.9, 1.0, 0.0, 0.0), 0.0)
		for at: int in range(first, kit.points.size()):
			var turn: int = (at - first) % (ribs * 6 + 1)
			var rib: float = 0.5 + 0.5 * cos(TAU * turn / 6.0)
			kit.points[at] -= kit.normals[at] * width * 0.2 * (1.0 - rib)
			kit.colors[at].g = lerpf(0.5, 1.12, rib)
			if turn % 6 == 0:
				if ((at - first) / (ribs * 6 + 1)) % 3 == 0:
					for spine: int in 4:
						var way: Vector3 = (kit.normals[at] + Vector3(kit.rng.randfn(), kit.rng.randfn(), kit.rng.randfn()) * 0.5).normalized()
						kit.leaf(kit.points[at], way, way.cross(Vector3.UP).normalized(), 0.13, 0.014, kit.normals[at], Color(0.0, 1.5, 0.0, 0.0))
	arm.call(Kit.curve(foot + Vector3(0.0, -0.2, 0.0), foot + Vector3(0.05, tall * 0.5, 0.0), foot + Vector3(0.0, tall, 0.0), 44), 0.36)
	for side: float in ([1.0, -1.0] if index != 1 else [-1.0]):
		var from: Vector3 = foot + Vector3(side * 0.2, tall * (0.42 if side > 0.0 else 0.32), 0.05)
		var elbow: Vector3 = from + Vector3(side * 0.75, -0.1, 0.0)
		var path: PackedVector3Array = Kit.curve(from, elbow, elbow + Vector3(side * 0.02, 0.85, 0.0), 22)
		for step: int in range(1, 14):
			path.append(elbow + Vector3(side * 0.02, 0.85 + step * 0.05 * (1.3 if side > 0.0 else 0.8), 0.0))
		arm.call(path, 0.23)
	for flower: int in 5:
		var angle: float = TAU * flower / 5.0
		for petal: int in 9:
			var way := Vector3(cos(angle) * 0.4 + cos(petal * 0.7) * 0.7, 1.0, sin(angle) * 0.4 + sin(petal * 0.7) * 0.7).normalized()
			kit.leaf(foot + Vector3(cos(angle) * 0.17, tall - 0.03, sin(angle) * 0.17), way, way.cross(Vector3(sin(petal * 0.7), 0.2, -cos(petal * 0.7))).normalized(), 0.19, 0.1, Vector3(0.0, 0.6, 0.8), Color(0.0, 1.1, 1.0, 0.0))


func deadwood(kit: Kit, index: int) -> void:
	_grow_dead(kit, Vector3(0.0, -0.1, 0.0), Vector3([0.12, -0.15][index], 1.0, 0.0), 1.95, 0.36, 0)


func _grow_dead(kit: Kit, from: Vector3, way: Vector3, length: float, width: float, depth: int) -> void:
	var to: Vector3 = from + way.normalized() * length
	var bend: Vector3 = from.lerp(to, 0.5) + Vector3(kit.rng.randf_range(-0.2, 0.2), 0.0, kit.rng.randf_range(-0.15, 0.15)) * length
	var radii: PackedFloat32Array = Kit.taper(width, width * 0.6, 10)
	if depth == 0:
		radii[0] *= 1.8
		radii[1] *= 1.3
	kit.tube(Kit.curve(from, bend, to, 10), radii, maxi(16 - depth * 2, 5), WOOD, 0.45, Vector2(7.0, 1.4))
	if depth >= 5:
		return
	var count: int = 3 if depth in [1, 2] else 2
	for index: int in count:
		var turn: float = (index - (count - 1) * 0.5) * kit.rng.randf_range(0.75, 1.15) + kit.rng.randf_range(-0.15, 0.15)
		var next := Vector3(way.x, way.y, way.z).normalized().rotated(Vector3(0.0, 0.0, 1.0), turn)
		next.z = kit.rng.randf_range(-0.45, 0.45)
		_grow_dead(kit, to, next, length * kit.rng.randf_range(0.55, 0.78), width * 0.56, depth + 1)


## The foot of a giant tree. Its upper end is far above the screen.
func trunk(kit: Kit, index: int) -> void:
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	var lean: float = [0.5, -0.4][index]
	for step: int in 61:
		var t: float = step / 60.0
		path.append(Vector3(lean * sin(t * 2.4), t * 13.4 - 0.3, 0.0))
		radii.append(1.02 + 1.35 * exp(-t * 9.0) - t * 0.12)
	var first: int = kit.points.size()
	kit.tube(path, radii, 120, Color(0.0, 0.95, 0.0, 1.0), 0.13, Vector2(26.0, 0.42))
	# Deep folds that run into the roots.
	for at: int in range(first, kit.points.size()):
		var turn: float = float((at - first) % 121) / 120.0
		var y: float = kit.points[at].y
		var fold: float = 0.5 + 0.5 * cos(turn * TAU * 7.0 + 0.5 * sin(y * 0.7 + index))
		var depth: float = lerpf(0.42, 0.1, smoothstep(0.0, 4.0, y))
		var out: Vector3 = kit.normals[at]
		kit.points[at] -= out * depth * (1.0 - fold)
		kit.colors[at].g *= lerpf(0.55, 1.08, fold)
		# Moss on the lower and the left side.
		var moss: float = smoothstep(0.02, 0.32, kit.noise.get_noise_3d(out.x * 1.6, y * 0.5, out.z * 1.6) + 0.3 * exp(-y * 0.35) - 0.12 - out.x * 0.08)
		kit.colors[at].r = moss * 0.85
	for root: int in 9:
		var angle: float = TAU * root / 9.0
		var foot := Vector3(cos(angle) * 2.7, -0.25, sin(angle) * 1.4)
		kit.tube(Kit.curve(Vector3(cos(angle) * 0.7, 1.5, sin(angle) * 0.6), Vector3(foot.x * 0.55, 0.2, foot.z * 0.55), foot, 14), Kit.taper(0.46, 0.09, 14), 16, Color(0.25, 0.9, 0.0, 1.0), 0.3, Vector2(9.0, 0.7))
	# Shelf fungi.
	for shelf: int in 4:
		var y: float = 3.1 + shelf * 0.42
		var center := Vector3(lean * sin(y / 13.4 * 2.4) + (0.86 if index == 0 else -0.86), y, 0.62)
		var wide: float = 0.52 - shelf * 0.07
		kit.surface(40, 14, func(u: float, v: float) -> Vector3:
			var r: float = sin(v * PI) * wide * (1.0 + 0.07 * sin(u * TAU * 5.0))
			return center + Vector3(cos(u * TAU) * r, -cos(v * PI) * 0.09 + r * 0.12, sin(u * TAU) * r * 0.7),
			func(_u: float, v: float, _at: Vector3) -> Color: return Color(0.0, 1.25 + 0.2 * sin(v * 40.0), 0.55, 0.2))


func spire(kit: Kit, index: int) -> void:
	for tip: int in 3:
		var x: float = [0.0, -1.05, 1.1][tip] * (1.0 if index != 1 else -1.0)
		var tall: float = [6.6, 3.7, 2.7][tip] * [1.0, 0.88, 0.95][index]
		var wide: float = [1.15, 0.8, 0.75][tip]
		_add_rock(kit, Vector3(x, -0.4, -0.3 if tip > 0 else 0.0), wide, tall, 1.0 + tip * 3.0)


## A rock with flat broken faces.
func _add_rock(kit: Kit, foot: Vector3, wide: float, tall: float, shift: float) -> void:
	var faces: int = 84
	var rows: int = 90
	var place := func(u: float, v: float) -> Vector3:
		var way := Vector3(cos(u * TAU), 0.0, sin(u * TAU))
		var y: float = v * tall
		var body: float = pow(1.0 - v, 0.62) * wide
		# Ledges and cracks.
		var ledge: float = kit.noise.get_noise_3d(way.x * 0.8 + shift, y * 0.75, way.z * 0.8) * 0.55
		var chip: float = absf(kit.noise.get_noise_3d(way.x * 2.2, y * 1.6 + shift * 7.0, way.z * 2.2)) * 0.55
		var fine: float = kit.noise.get_noise_3d(way.x * 7.0, y * 5.0 + shift, way.z * 7.0) * 0.1
		var r: float = maxf(body * (1.0 + ledge - chip + fine), 0.0)
		return foot + Vector3(way.x * r + 0.25 * sin(v * 2.0 + shift) * v, y, way.z * r)
	kit.surface(faces, rows, place, func(u: float, v: float, at: Vector3) -> Color:
		var band: float = 0.5 + 0.5 * sin(at.y * 7.0 + 2.0 * kit.noise.get_noise_2d(at.x * 0.6, at.y * 0.4))
		var crack: float = absf(kit.noise.get_noise_3d(cos(u * TAU) * 1.4 + shift * 2.0, v * tall * 0.55, sin(u * TAU) * 1.4))
		var glow: float = 1.0 - smoothstep(0.012, 0.03, crack)
		return Color(smoothstep(0.75, 1.0, v) * 0.6, lerpf(0.78, 1.05, band), glow, 1.0))


func crystal(kit: Kit, index: int) -> void:
	for shard: int in 9:
		var lean: float = (shard - 4) * 0.17 + kit.rng.randf_range(-0.07, 0.07)
		var tall: float = (5.1 - absf(shard - 4.0) * 0.72) * kit.rng.randf_range(0.72, 1.05) * [1.0, 0.85, 0.95][index]
		var wide: float = kit.rng.randf_range(0.27, 0.46) * (1.0 - absf(shard - 4.0) * 0.06)
		var foot := Vector3((shard - 4) * 0.33, -0.2, kit.rng.randf_range(-0.7, 0.5))
		var up := Vector3(sin(lean), cos(lean), kit.rng.randf_range(-0.08, 0.16)).normalized()
		var side: Vector3 = up.cross(Vector3(0.0, 0.0, 1.0)).normalized()
		var other: Vector3 = side.cross(up)
		var turn: float = kit.rng.randf() * TAU
		for face: int in 6:
			var a: float = turn + TAU * face / 6.0
			var b: float = turn + TAU * (face + 1) / 6.0
			var pa: Vector3 = (side * cos(a) + other * sin(a)) * wide
			var pb: Vector3 = (side * cos(b) + other * sin(b)) * wide
			var normal: Vector3 = (pa + pb).normalized()
			var tint := Color(float(shard % 2), lerpf(0.75, 1.15, float(face % 3) / 2.0), 0.25, 0.0)
			var low := Color(tint.r, tint.g * 0.45, 0.6, 0.0)
			var tip: Vector3 = foot + up * tall
			kit.quad(kit.point(foot + pa * 0.85, normal, low), kit.point(foot + up * tall * 0.78 + pa, normal, tint), kit.point(foot + up * tall * 0.78 + pb, normal, tint), kit.point(foot + pb * 0.85, normal, low))
			var bright := Color(tint.r, 1.35, 0.5, 0.0)
			var slope: Vector3 = (normal + up * 0.6).normalized()
			kit.quad(kit.point(foot + up * tall * 0.78 + pa, slope, tint), kit.point(tip, slope, bright), kit.point(tip, slope, bright), kit.point(foot + up * tall * 0.78 + pb, slope, tint))
	for stone: int in 7:
		kit.blob(Vector3((stone - 3) * 0.5, -0.02, 0.6), Vector3(0.36, 0.26, 0.3) * kit.rng.randf_range(0.7, 1.2), Color(0.0, 0.5, 0.0, 1.0), 0.5, 1.6)


## A range of mountains whose left and right ends meet.
func mountain(kit: Kit, _index: int) -> void:
	var width: float = 20.48
	var calm := FastNoiseLite.new()
	calm.seed = 5
	calm.frequency = 1.0
	calm.fractal_type = FastNoiseLite.FRACTAL_NONE
	var height := func(x: float, z: float) -> float:
		var angle: float = x / width * TAU
		var c := Vector3(cos(angle) * 3.26, sin(angle) * 3.26, z)
		var ridge: float = 0.0
		var size: float = 1.0
		for octave: int in 7:
			var n: float = 1.0 - absf(calm.get_noise_3dv(c * (0.2 * pow(2.05, octave)) + Vector3(octave * 11.0, 0.0, 0.0))) * 1.7
			ridge += size * n * n * (1.0 if octave == 0 else clampf(ridge * 0.62, 0.0, 1.0))
			size *= 0.4
		return ridge * 2.5 * smoothstep(5.4, 0.0, absf(z)) - 0.15
	kit.surface(900, 190, func(u: float, v: float) -> Vector3:
		var x: float = (0.5 - u) * width * 1.02
		var z: float = lerpf(4.8, -2.0, v)
		return Vector3(x, height.call(x, z), z),
		func(_u: float, _v: float, at: Vector3) -> Color:
			var e: float = 0.05
			var slope: float = absf((height.call(at.x + e, at.z) as float) - (height.call(at.x - e, at.z) as float)) / e
			var snow: float = smoothstep(2.0, 2.9, at.y + 0.5 * kit.noise.get_noise_2d(at.x * 2.0, at.z * 2.0)) * (1.0 - smoothstep(2.4, 5.0, slope))
			return Color(smoothstep(1.7, 0.5, at.y) * (1.0 - smoothstep(1.5, 3.5, slope)), lerpf(0.92, 1.3, snow), snow, 0.6))


func cloud(kit: Kit, index: int) -> void:
	for puff: int in 46:
		var share: float = kit.rng.randf_range(-1.0, 1.0)
		var arch: float = 1.0 - share * share
		var at := Vector3(share * 2.35, 0.75 + arch * kit.rng.randf_range(0.0, [1.35, 0.95, 1.15][index]), kit.rng.randf_range(-0.6, 0.6) * arch)
		var size: float = kit.rng.randf_range(0.3, 0.52) * (0.55 + arch * 0.75)
		kit.surface(40, 40, func(u: float, v: float) -> Vector3:
			var way := Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI))
			var wool: float = 0.24 * kit.noise.get_noise_3dv((at + way * size) * 1.9) + 0.14 * kit.noise.get_noise_3dv((at + way * size) * 5.0)
			var spot: Vector3 = at + way * size * (1.0 + wool)
			spot.y = maxf(spot.y, 0.55 + 0.08 * kit.noise.get_noise_2d(spot.x * 2.0, spot.z * 2.0))
			return spot,
			func(_u: float, _v: float, here: Vector3) -> Color: return Color(0.0, lerpf(0.72, 1.08, smoothstep(0.45, 1.9, here.y)), 0.0, 0.0))
