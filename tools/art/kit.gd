@warning_ignore_start("unsafe_call_argument", "integer_division")
extends RefCounted
## Builds meshes for the pictures of the game. See bake.gd.
##
## Every point has a colour whose channels mean: r = second tint (leaves) instead of the first (wood, stone),
## g = brightness, b = glow, a = roughness of the surface. For pictures in full colour it is simply the colour.

var points := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var uvs := PackedVector2Array()
var indices := PackedInt32Array()
var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()


func _init(kit_seed: int = 1) -> void:
	rng.seed = kit_seed
	noise.seed = kit_seed
	noise.frequency = 1.0
	noise.fractal_octaves = 3


func build() -> MeshInstance3D:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return node


func point(at: Vector3, normal: Vector3, color: Color, uv := Vector2.ZERO) -> int:
	points.append(at)
	normals.append(normal.normalized())
	colors.append(color)
	uvs.append(uv)
	return points.size() - 1


func quad(a: int, b: int, c: int, d: int) -> void:
	indices.append_array([a, b, c, a, c, d])


## A grid of points given by a function (u, v) -> Vector3, with smooth normals. u goes around, v along.
func surface(steps_u: int, steps_v: int, place: Callable, tint: Callable) -> void:
	var first: int = points.size()
	for v: int in steps_v + 1:
		for u: int in steps_u + 1:
			var at := Vector2(float(u) / steps_u, float(v) / steps_v)
			var here: Vector3 = place.call(at.x, at.y)
			var e: float = 0.004
			var du: Vector3 = (place.call(at.x + e, at.y) as Vector3) - (place.call(at.x - e, at.y) as Vector3)
			var dv: Vector3 = (place.call(at.x, at.y + e) as Vector3) - (place.call(at.x, at.y - e) as Vector3)
			var normal: Vector3 = dv.cross(du)
			if normal.length_squared() < 1e-14:
				normal = here
			point(here, normal, tint.call(at.x, at.y, here), at)
	for v: int in steps_v:
		for u: int in steps_u:
			var a: int = first + v * (steps_u + 1) + u
			quad(a, a + 1, a + steps_u + 2, a + steps_u + 1)


## A bent tube with its own radius at every point of the path, for trunks and branches.
func tube(path: PackedVector3Array, radii: PackedFloat32Array, sides: int, color: Color, bump: float = 0.0, grain := Vector2(6.0, 1.5)) -> void:
	var first: int = points.size()
	var side := Vector3(0.0, 0.0, 1.0)
	var along: float = 0.0
	for index: int in path.size():
		var way: Vector3 = (path[mini(index + 1, path.size() - 1)] - path[maxi(index - 1, 0)]).normalized()
		side = (side - way * side.dot(way)).normalized()
		var other: Vector3 = way.cross(side)
		if index > 0:
			along += path[index].distance_to(path[index - 1])
		for turn: int in sides + 1:
			var angle: float = TAU * turn / sides
			var out: Vector3 = side * cos(angle) + other * sin(angle)
			var rough: float = noise.get_noise_3d(cos(angle) * grain.x * 0.4, sin(angle) * grain.x * 0.4, along * grain.y) * bump
			var shade: Color = color
			shade.g *= clampf(1.0 + rough * 1.6, 0.35, 1.5)
			point(path[index] + out * radii[index] * (1.0 + rough), out, shade, Vector2(float(turn) / sides * grain.x, along * grain.y))
	for index: int in path.size() - 1:
		for turn: int in sides:
			var a: int = first + index * (sides + 1) + turn
			quad(a, a + sides + 1, a + sides + 2, a + 1)


## A smooth path through a few points, with radii.
static func curve(from: Vector3, bend: Vector3, to: Vector3, steps: int) -> PackedVector3Array:
	var path := PackedVector3Array()
	for index: int in steps + 1:
		var t: float = float(index) / steps
		path.append(from.lerp(bend, t).lerp(bend.lerp(to, t), t))
	return path


static func taper(from: float, to: float, steps: int, power: float = 1.0) -> PackedFloat32Array:
	var radii := PackedFloat32Array()
	for index: int in steps + 1:
		radii.append(lerpf(from, to, pow(float(index) / steps, power)))
	return radii


## A lump of any proportions. [param bump] moves the surface in and out by noise.
func blob(center: Vector3, radii: Vector3, color: Color, bump: float = 0.0, scale: float = 2.0, detail: int = 24) -> void:
	surface(detail, detail, func(u: float, v: float) -> Vector3:
		var way := Vector3(cos(u * TAU) * sin(v * PI), -cos(v * PI), sin(u * TAU) * sin(v * PI))
		return center + way * radii * (1.0 + bump * noise.get_noise_3dv(way * scale + center)),
		func(_u: float, _v: float, at: Vector3) -> Color:
			var shade: Color = color
			shade.g *= clampf(1.0 + 0.6 * bump * 4.0 * noise.get_noise_3dv(at * scale * 2.0), 0.5, 1.4)
			return shade)


## Turns a profile of (radius, height) points around the vertical axis.
func lathe(profile: PackedVector2Array, center: Vector3, sides: int, tint: Callable, wobble: float = 0.0) -> void:
	surface(sides, (profile.size() - 1) * 3, func(u: float, v: float) -> Vector3:
		var share: float = clampf(v, 0.0, 1.0) * (profile.size() - 1)
		var at: Vector2 = _smooth(profile, share)
		var wave: float = 1.0 + wobble * noise.get_noise_3d(cos(u * TAU) * 1.3, sin(u * TAU) * 1.3, at.y)
		return center + Vector3(cos(u * TAU) * at.x * wave, at.y, sin(u * TAU) * at.x * wave), tint)


static func _smooth(profile: PackedVector2Array, share: float) -> Vector2:
	var index: int = mini(int(share), profile.size() - 2)
	var before: Vector2 = profile[maxi(index - 1, 0)]
	var after: Vector2 = profile[mini(index + 2, profile.size() - 1)]
	return profile[index].cubic_interpolate(profile[index + 1], before, after, share - index)


## One leaf: a bent diamond. Its light mostly follows [param out], so that a crown looks round.
func leaf(at: Vector3, way: Vector3, side: Vector3, length: float, width: float, out: Vector3, color: Color, own: float = 0.35) -> void:
	var face: Vector3 = way.cross(side).normalized()
	if face.z < 0.0:
		face = -face
	var normal: Vector3 = out.lerp(face, own)
	var a: int = point(at, normal, color, Vector2(0.5, 0.0))
	var b: int = point(at + way * length * 0.45 + side * width * 0.5 - face * width * 0.12, normal + side * 0.25, color, Vector2(1.0, 0.45))
	var c: int = point(at + way * length, normal, color, Vector2(0.5, 1.0))
	var d: int = point(at + way * length * 0.45 - side * width * 0.5 - face * width * 0.12, normal - side * 0.25, color, Vector2(0.0, 0.45))
	quad(a, b, c, d)


## A cloud of leaves around a twig.
func leaves(center: Vector3, radii: Vector3, count: int, size: float, color: Color, droop: float = 0.3, slim: float = 0.5) -> void:
	for index: int in count:
		var out := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
		var depth: float = pow(rng.randf(), 0.42)
		var at: Vector3 = center + out * radii * depth
		var way: Vector3 = (Vector3(rng.randfn(), rng.randfn() - droop, rng.randfn()) + out * 0.8).normalized()
		var side: Vector3 = way.cross(Vector3(rng.randfn(), rng.randfn(), rng.randfn())).normalized()
		var tint: Color = color
		# Dark inside and below, and no two leaves alike.
		tint.g *= lerpf(0.42, 1.0, depth) * rng.randf_range(0.78, 1.18) * lerpf(0.75, 1.08, out.y * 0.5 + 0.5)
		var length: float = size * rng.randf_range(0.7, 1.25)
		leaf(at, way, side, length, length * slim, (out + Vector3(0.0, 0.25, 0.35)).normalized(), tint)
