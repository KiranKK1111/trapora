class_name HeroHead
extends RefCounted
## Draws the face, the hair and the ears of a hero. Used once, when a rig is built.

const WHITE := Color("fffdf8")
const LASH := Color("2c1c3c")
const HEAD: int = HeroRig.Bone.HEAD

var _rig: HeroRig
var _mesh: HeroMesh
var _hero: HeroDefinition
var _face: PackedVector2Array


func _init(rig: HeroRig, mesh: HeroMesh) -> void:
	_rig = rig
	_mesh = mesh
	_hero = rig.hero
	# Round at the back, a soft cheek and a small chin towards the walking direction.
	_face = HeroMesh.smooth([Vector2(-13.5, -3.0), Vector2(-10.0, -13.0), Vector2(1.0, -16.0), Vector2(11.5, -11.5), Vector2(14.2, -2.5),
			Vector2(13.6, 4.5), Vector2(10.6, 10.0), Vector2(5.6, 13.8), Vector2(0.4, 12.6), Vector2(-7.0, 8.5), Vector2(-12.0, 4.0)])


## Hair that hangs behind the body.
func add_behind() -> void:
	var color: Color = _hero.hair_color
	var tip: Color = color.lightened(0.16)
	match _hero.hair:
		HeroDefinition.Hair.PONYTAIL:
			_add_strand(Vector2(-14.0, -10.0), 27.0, Vector3(5.0, 9.0, 0.6), tip, 0.7, 0.75, 0.05)
			_add_strand(Vector2(-14.5, -9.0), 35.0, Vector3(6.0, 11.5, 0.5), tip, 0.85, 0.42, 0.06)
		HeroDefinition.Hair.LONG:
			_add_strand(Vector2(-13.0, 1.0), 34.0, Vector3(9.0, 9.0, 0.5), tip, 0.75, 0.24, 0.05)
			_add_strand(Vector2(-3.0, 2.0), 36.0, Vector3(11.0, 10.0, 0.5), tip, 0.5, 0.02, 0.05)
			_add_strand(Vector2(-8.5, 1.0), 42.0, Vector3(13.0, 13.0, 0.5), tip, 0.62, 0.12, 0.06)
		HeroDefinition.Hair.WAVY:
			_add_strand(Vector2(-13.5, 0.0), 40.0, Vector3(9.0, 10.0, 0.6), tip, 0.75, 0.26, 0.3)
			_add_strand(Vector2(-3.0, 2.0), 38.0, Vector3(11.0, 10.0, 0.6), tip, 0.5, 0.0, 0.26)
			_add_strand(Vector2(-8.5, 1.0), 47.0, Vector3(13.0, 13.0, 0.6), tip, 0.62, 0.12, 0.28)
		HeroDefinition.Hair.BRAIDS:
			_add_braid(Vector2(-10.0, 8.0))
	if _hero.ears == HeroDefinition.Ears.NONE and _hero.hair == HeroDefinition.Hair.BUNS:
		for x: float in [-12.5, 8.5]:
			var bun: PackedVector2Array = OrganicShape.ellipse(Vector2(x, -17.0), Vector2(6.8, 6.4), -0.3, 20)
			_mesh.add(HEAD, bun, color)
			for turn: float in [0.0, 1.9]:
				_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(x - 4.5 + turn, -14.5), Vector2(x - 2.0 + turn, -21.5), Vector2(x + 4.5, -19.5 + turn), 0.4, 0.9), HeroMesh.dim(color, 0.9), HeroMesh.dim(color, 0.9))


func add_face() -> void:
	_add_ear(true)
	_add_back_hair()
	_mesh.add_edge(HEAD, _face, _hero.skin)
	_mesh.add_plain(HEAD, _face, _hero.skin.lightened(0.06), _hero.skin)
	_mesh.add_crescent(HEAD, _face, Vector2(2.2, -1.8), HeroMesh.dim(_hero.skin, 0.34))
	if _hero.ears == HeroDefinition.Ears.NONE or _hero.ears == HeroDefinition.Ears.ELF:
		_add_human_ear()
	_add_features()
	_add_front_hair()
	_add_ear(false)


func _add_strand(at: Vector2, length: float, widths: Vector3, tip: Color, sway: float, rest: float, waves: float) -> void:
	_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, at, length, widths, _hero.hair_color, tip, sway, rest, 0.0, waves))


func _add_braid(at: Vector2) -> void:
	_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, at, 30.0, Vector3(5.5, 7.5, 3.0), _hero.hair_color, _hero.hair_color.lightened(0.1), 0.7, 0.2, 0.0, 0.2))
	_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, at + Vector2(-2.0, 1.0), 33.0, Vector3(2.0, 2.4, 6.5), _hero.trim, _hero.trim.lightened(0.2), 0.7, 0.2, 0.0, 0.2))


func _add_back_hair() -> void:
	var color: Color = HeroMesh.dim(_hero.hair_color, 0.62)
	match _hero.hair:
		HeroDefinition.Hair.NONE:
			return
		HeroDefinition.Hair.BOB:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-18.5, -4.0), Vector2(-12.0, -15.0), Vector2(6.0, -14.0), Vector2(13.0, 2.0), Vector2(12.0, 11.0), Vector2(3.0, 14.0),
					Vector2(-6.0, 15.5), Vector2(-17.5, 15.0), Vector2(-20.5, 7.0)]), color)
		HeroDefinition.Hair.LONG, HeroDefinition.Hair.WAVY:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-18.0, -4.0), Vector2(-12.0, -15.0), Vector2(6.0, -14.0), Vector2(12.0, 0.0), Vector2(6.0, 12.0), Vector2(-4.0, 17.0), Vector2(-15.0, 16.0), Vector2(-19.0, 6.0)]), color)
		HeroDefinition.Hair.CURLY:
			var curls: Array[PackedVector2Array] = []
			for index: int in 13:
				var around: float = PI * (0.62 + 0.105 * index)
				curls.append(OrganicShape.ellipse(Vector2(-1.5, -2.0) + Vector2.from_angle(around) * Vector2(16.0, 16.0), Vector2(6.8, 6.6), 0.0, 16))
			_mesh.add_mass(HEAD, curls, _hero.hair_color)
		_:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-17.5, -5.0), Vector2(-10.0, -15.0), Vector2(4.0, -15.0), Vector2(6.0, 0.0), Vector2(-4.0, 11.0), Vector2(-13.0, 11.0), Vector2(-17.5, 4.0)]), color)


func _add_features() -> void:
	var skin: Color = _hero.skin
	for index: int in 2:
		# The far eye is narrower, which turns the face towards the walking direction.
		var at := Vector2(0.6 + index * 9.6, 2.0)
		var wide: float = 4.1 - index * 0.8
		_add_eye(HeroRig.Bone.EYES_OPEN, at, wide, 5.7, index * 2.0 - 1.0)
		_add_eye(HeroRig.Bone.EYES_WIDE, at, wide + 0.3, 6.5, index * 2.0 - 1.0)
		_mesh.add_plain(HeroRig.Bone.EYES_CLOSED, OrganicShape.tapered(at + Vector2(-wide - 0.6, 1.2), at + Vector2(0.0, 5.2), at + Vector2(wide + 0.2, 1.4), 1.0, 1.4, 8), LASH, LASH)
		_mesh.add_plain(HeroRig.Bone.EYES_HAPPY, HeroMesh.smooth([at + Vector2(-wide - 0.6, 2.6), at + Vector2(-wide * 0.5, -2.0), at + Vector2(wide * 0.5, -2.2), at + Vector2(wide + 0.5, 2.4), at + Vector2(wide * 0.4, -0.2), at + Vector2(-wide * 0.4, 0.0)]), LASH, LASH)
		if _hero.has_lashes:
			for mood: int in [HeroRig.Bone.EYES_CLOSED, HeroRig.Bone.EYES_HAPPY]:
				var outer: float = index * 2.0 - 1.0
				_mesh.add_plain(mood, HeroMesh.lock(at + Vector2(outer * wide * 0.7, 2.0), at + Vector2(outer * (wide + 1.4), 2.2), at + Vector2(outer * (wide + 2.4), 0.6), 1.3, 0.2, 4), LASH, LASH)
		var blush := Color(1.0, 0.36, 0.42, 0.2)
		var cheek: Vector2 = at + Vector2(index * 5.0 - 3.4, 6.6)
		for size: float in [1.0, 0.62]:
			_mesh.add_within(HEAD, OrganicShape.ellipse(cheek, Vector2(3.6 - index * 1.3, 2.2) * size, 0.0, 14), _face, blush)
		var brow: Color = _hero.hair_color.darkened(0.3).lerp(LASH, 0.25)
		var heavy: float = 1.0 if _hero.has_lashes else 1.5
		_mesh.add_plain(HEAD, OrganicShape.tapered(at + Vector2((index * 2.0 - 1.0) * (3.6 - index * 0.6), -7.4), at + Vector2(0.0, -10.4), at + Vector2((1.0 - index * 2.0) * 2.4, -9.4), 0.5, heavy, 6), brow, brow)
	_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(8.0, 6.9), Vector2(0.9, 0.55), 0.0, 8), HeroMesh.dim(skin, 0.9), HeroMesh.dim(skin, 0.9))
	var lips: Color = Color("c2455c") if _hero.has_lashes else Color("7a3345")
	_mesh.add_plain(HeroRig.Bone.MOUTH_SMILE, OrganicShape.tapered(Vector2(4.2, 9.2), Vector2(6.4, 11.6), Vector2(8.8, 8.8), 0.8, 1.1, 8), lips, lips)
	_mesh.add_plain(HeroRig.Bone.MOUTH_OPEN, HeroMesh.smooth([Vector2(3.8, 8.7), Vector2(6.2, 9.1), Vector2(9.2, 8.5), Vector2(8.4, 11.2), Vector2(6.4, 12.6), Vector2(4.6, 11.4)]), Color("7c2440"), Color("ff7d86"))
	_mesh.add_plain(HeroRig.Bone.MOUTH_OPEN, [Vector2(4.6, 9.1), Vector2(8.4, 8.9), Vector2(8.0, 9.9), Vector2(5.2, 10.0)], WHITE, WHITE)


## [param outer] is the side of the temple. There the lid is lower and thicker, which makes a kind look.
func _add_eye(bone: int, at: Vector2, wide: float, tall: float, outer: float) -> void:
	var color: Color = _hero.eyes
	var white: PackedVector2Array = OrganicShape.ellipse(at, Vector2(wide, tall), 0.0, 20)
	_mesh.add_plain(bone, white, Color("e6e2f2"), Color.WHITE)
	# A large iris, dark above and glowing below.
	var iris := Vector2(wide * 0.84, tall * 0.9)
	_mesh.add_plain(bone, OrganicShape.ellipse(at + Vector2(0.35, 0.3), iris, 0.0, 18), color.darkened(0.72).lerp(LASH, 0.3), color.darkened(0.3))
	_mesh.add_plain(bone, OrganicShape.ellipse(at + Vector2(0.35, 1.0), iris * Vector2(0.8, 0.76), 0.0, 16), color.darkened(0.45), color.lightened(0.42))
	_mesh.add_plain(bone, OrganicShape.ellipse(at + Vector2(0.45, 0.4), Vector2(1.25, 2.1), 0.0, 12), LASH, LASH)
	_mesh.add_plain(bone, OrganicShape.ellipse(at + Vector2(0.5, tall * 0.62), Vector2(iris.x * 0.52, 0.9), 0.0, 10), Color(color.lightened(0.75), 0.75), Color(color.lightened(0.75), 0.75))
	_mesh.add_plain(bone, OrganicShape.ellipse(at + Vector2(-1.05, -tall * 0.42), Vector2(1.45, 1.75), 0.35, 12), Color.WHITE, Color.WHITE)
	_mesh.add_plain(bone, OrganicShape.ellipse(at + Vector2(1.5, tall * 0.36), Vector2(0.75, 0.85), 0.0, 8), Color(1, 1, 1, 0.92), Color(1, 1, 1, 0.92))
	# The upper lid is one swift stroke.
	var out: float = wide * outer
	_mesh.add_plain(bone, HeroMesh.smooth([at + Vector2(out * 1.22, -tall * 0.05), at + Vector2(out * 0.86, -tall * 0.76), at + Vector2(0.0, -tall * 1.14), at + Vector2(-out * 0.6, -tall * 0.98),
			at + Vector2(-out * 0.94, -tall * 0.62), at + Vector2(-out * 0.5, -tall * 0.82), at + Vector2(0.0, -tall * 0.86), at + Vector2(out * 0.66, -tall * 0.5)], 3), LASH, LASH)
	if _hero.has_lashes:
		var tip := Vector2(outer, 1.0)
		_mesh.add_plain(bone, HeroMesh.lock(at + Vector2(out * 0.7, -tall * 0.5), at + Vector2(out, -tall * 0.5) + tip * Vector2(1.2, 0.0), at + Vector2(out, -tall * 0.86) + tip * Vector2(2.6, 0.0), 1.9, 0.2, 5), LASH, LASH)
		_mesh.add_plain(bone, HeroMesh.lock(at + Vector2(out * 0.9, -tall * 0.15), at + Vector2(out, -tall * 0.1) + tip * Vector2(0.9, 0.0), at + Vector2(out, -tall * 0.34) + tip * Vector2(2.2, 0.0), 1.3, 0.1, 5), LASH, LASH)
	_mesh.add_plain(bone, OrganicShape.tapered(at + Vector2(-wide * 0.6, tall * 0.86), at + Vector2(0.0, tall * 1.1), at + Vector2(wide * 0.7, tall * 0.78), 0.3, 0.5, 5), Color(LASH, 0.55), Color(LASH, 0.55))


## The crown and the strands that fall over the forehead, drawn as one mass with a shadow on the skin.
func _add_front_hair() -> void:
	var color: Color = _hero.hair_color
	var shapes: Array[PackedVector2Array] = []
	var crown: PackedVector2Array = [Vector2(-17.6, 3.0), Vector2(-18.6, -6.0), Vector2(-14.0, -16.5), Vector2(-3.5, -20.8), Vector2(8.0, -18.6), Vector2(15.0, -11.5),
			Vector2(15.6, -6.0), Vector2(8.0, -10.0), Vector2(-3.0, -9.5), Vector2(-9.5, -4.0), Vector2(-12.0, 3.0)]
	var strands: Array[PackedVector2Array] = []
	match _hero.hair:
		HeroDefinition.Hair.NONE:
			return
		HeroDefinition.Hair.SPIKY:
			strands = [_curve(-10, -12, -22, -12, -27, -18, 11, 3), _curve(-8, -14, -15, -22, -17, -30, 11, 3), _curve(-2, -15, -2, -25, 1, -33, 12, 3), _curve(5, -14, 9, -22, 15, -27, 11, 3),
					_curve(-12, -6, -22, -4, -28, -6, 10, 3), _curve(-12, 0, -19, 5, -25, 6, 9, 3), _curve(8, -13, 17, -15, 21, -11, 8, 3),
					_curve(9, -14, 15, -8, 15.5, 0, 7, 2), _curve(3, -15, 9, -9, 8.5, -2.5, 8, 2), _curve(-3, -15, 1, -9, 1, -3, 8, 2), _curve(-9, -12, -6, -5, -6.5, 2, 7, 3), _curve(-13, -8, -11, 2, -11, 9, 6, 2)]
		HeroDefinition.Hair.CURLY:
			for x: float in [-13.0, -8.0, -2.0, 4.5, 10.5]:
				shapes.append(OrganicShape.ellipse(Vector2(x, -9.6 - 2.6 * cos(x * 0.14)), Vector2(4.9, 4.4), 0.0, 16))
			shapes.append(OrganicShape.ellipse(Vector2(-13.0, -3.0), Vector2(4.6, 4.8), 0.0, 16))
			shapes.append(OrganicShape.ellipse(Vector2(-2.0, -13.5), Vector2(14.0, 6.0), 0.0, 20))
		HeroDefinition.Hair.BOB:
			strands = [_curve(-12, -8, -16, 6, -9, 17, 9, 4), _curve(-15, -4, -21, 8, -15, 16.5, 8, 4), _curve(12, -11, 17.5, 0, 13, 10, 5, 2.5),
					_curve(-7, -14, -7, -8, -5.5, -2.8, 8, 3), _curve(-1, -16, 0, -9, 0.2, -3.6, 8, 3), _curve(5, -16, 6.6, -9, 5.8, -3.8, 8, 3), _curve(10, -14, 13, -9, 11.6, -3.6, 7, 2.5)]
		HeroDefinition.Hair.LONG:
			strands = [_curve(-11, -10, -14, 6, -8.5, 20, 8, 4), _curve(12, -12, 18, 0, 14.5, 13, 5, 2.5),
					_curve(3, -18, -8, -14, -9.5, 0, 9, 3), _curve(3, -18, -3, -12, -4.5, -3.5, 8, 2.5), _curve(3, -18, 13, -16, 15, -2, 8, 2.5), _curve(3, -17, 8, -12, 9.6, -5, 6, 2)]
		HeroDefinition.Hair.WAVY:
			strands = [_curve(-11, -10, -17, 4, -8, 11, 9, 4), _curve(-9, 6, -14, 15, -7, 22, 6, 4), _curve(12, -12, 19, 0, 13, 11, 5, 3),
					_curve(5, -18, -9, -16, -10, -1, 9, 4), _curve(5, -18, -2, -13, -3.5, -4, 8, 3), _curve(4, -18, 14, -16, 15, -3, 8, 3)]
		HeroDefinition.Hair.PONYTAIL:
			strands = [_curve(-10, -10, -12, 3, -7.5, 12, 5.5, 2), _curve(12, -12, 17, -3, 14.2, 7, 4.5, 2),
					_curve(-5, -17, 4, -13, 5.5, -3.4, 8, 3), _curve(-6, -16, -2, -10, -1.5, -3.2, 7, 2.5), _curve(-3, -18, 11, -15, 12.6, -4, 7, 3), _curve(-9, -13, -8, -6, -7, -1, 6, 2)]
		HeroDefinition.Hair.BUNS, HeroDefinition.Hair.BRAIDS:
			strands = [_curve(-10, -10, -13, 2, -9, 11, 6, 2.5), _curve(12, -12, 17.5, -2, 13.8, 8, 4.5, 2),
					_curve(2, -18, -8, -13, -7.5, -2.4, 8, 3), _curve(2, -18, -1, -11, -1.4, -4, 7, 2.5), _curve(2, -18, 7, -12, 5.4, -4.4, 7, 2.5), _curve(3, -18, 12, -15, 12, -4.4, 7, 2.5)]
		_:
			strands = [_curve(-10, -10, -12, 0, -8.5, 7.5, 6, 2), _curve(-4, -18, 11, -17, 15.4, -5, 9, 3), _curve(-5, -17, 7, -14, 10.4, -3.6, 8, 3),
					_curve(-6, -16, 2, -12, 4.2, -2.8, 8, 3), _curve(-8, -14, -4, -9, -3.4, -2.2, 8, 2.5), _curve(-6, -17, -8, -24, -14, -25, 6, 2), _curve(-14, -8, -20, -4, -22, 2, 7, 2)]
	if _hero.hair != HeroDefinition.Hair.CURLY:
		shapes.append(HeroMesh.smooth(crown))
	shapes.append_array(strands)
	for shape: PackedVector2Array in shapes:
		_mesh.add_within(HEAD, Transform2D(0.0, Vector2(0.5, 2.0)) * shape, _face, HeroMesh.dim(_hero.skin, 0.5))
	_mesh.add_mass(HEAD, shapes, color)
	_add_shine(strands, color)




## Fine lines that follow the strands, and the bright band that every cartoon hero has around the head.
func _add_shine(strands: Array[PackedVector2Array], color: Color) -> void:
	var line: Color = Color(HeroMesh.dim(color, 1.0).darkened(0.12), 0.8)
	for strand: PackedVector2Array in strands:
		@warning_ignore("integer_division")
		var half: int = strand.size() / 2
		var side := PackedVector2Array()
		for index: int in range(1, half + 1):
			side.append(strand[index])
		for index: int in range(half, 0, -1):
			side.append(strand[index].lerp(strand[strand.size() - 1 - index], 0.13))
		_mesh.add_sliver(HEAD, side, line)
	var glow: Color = color.lightened(0.62)
	if _hero.hair == HeroDefinition.Hair.CURLY:
		for at: Vector2 in [Vector2(-11.0, -14.5), Vector2(-3.0, -18.0), Vector2(6.0, -15.5), Vector2(-15.5, -7.0)]:
			_mesh.add_plain(HEAD, OrganicShape.ellipse(at, Vector2(2.6, 1.3), -0.3, 10), Color(glow, 0.5), Color(glow, 0.2))
		return
	_mesh.add_plain(HEAD, HeroMesh.smooth([Vector2(-14.2, -7.4), Vector2(-9.4, -13.6), Vector2(-2.6, -16.2), Vector2(-1.8, -13.4), Vector2(-7.6, -10.8), Vector2(-12.6, -5.0)]), Color(glow, 0.8), Color(glow, 0.42))
	_mesh.add_plain(HEAD, HeroMesh.smooth([Vector2(0.4, -16.4), Vector2(5.2, -15.8), Vector2(9.4, -13.2), Vector2(8.6, -11.4), Vector2(4.6, -13.4), Vector2(0.8, -13.8)]), Color(glow, 0.7), Color(glow, 0.36))


func _curve(from_x: float, from_y: float, over_x: float, over_y: float, to_x: float, to_y: float, root: float, belly: float) -> PackedVector2Array:
	return HeroMesh.lock(Vector2(from_x, from_y), Vector2(over_x, over_y), Vector2(to_x, to_y), root, belly)


func _add_human_ear() -> void:
	var ear: PackedVector2Array = OrganicShape.ellipse(Vector2(-9.0, 4.0), Vector2(2.9, 3.8), 0.15, 14)
	var inner: PackedVector2Array = OrganicShape.ellipse(Vector2(-8.7, 4.2), Vector2(1.5, 2.3), 0.15, 10)
	if _hero.ears == HeroDefinition.Ears.ELF:
		ear = HeroMesh.smooth([Vector2(-6.5, 7.0), Vector2(-7.0, 0.5), Vector2(-14.0, -3.0), Vector2(-25.0, -9.0), Vector2(-18.0, 2.5), Vector2(-11.0, 7.5)])
		inner = HeroMesh.smooth([Vector2(-8.6, 4.6), Vector2(-9.0, 1.4), Vector2(-14.5, -1.0), Vector2(-20.0, -5.0), Vector2(-15.5, 1.8)])
	elif _hero.hair in [HeroDefinition.Hair.BOB, HeroDefinition.Hair.LONG, HeroDefinition.Hair.WAVY, HeroDefinition.Hair.CURLY]:
		return
	_mesh.add(HEAD, ear, _hero.skin)
	_mesh.add_plain(HEAD, inner, HeroMesh.dim(_hero.skin, 0.6), HeroMesh.dim(_hero.skin, 0.35))


func _add_ear(is_far: bool) -> void:
	var bone: int = HeroRig.Bone.EARS
	var color: Color = HeroMesh.dim(_hero.hair_color, 0.5) if is_far else _hero.hair_color
	var inner := Color("ffb1ba")
	# The bone sits at the back of the crown. The far ear is a little ahead.
	var at: float = 13.0 if is_far else -3.0
	match _hero.ears:
		HeroDefinition.Ears.CAT:
			_mesh.add(bone, HeroMesh.smooth([Vector2(at - 6.5, 1.5), Vector2(at - 6.2, -8.0), Vector2(at - 4.4, -16.0), Vector2(at + 2.0, -11.0), Vector2(at + 7.0, -3.0), Vector2(at + 2.0, 1.0)]), color)
			_mesh.add_plain(bone, HeroMesh.smooth([Vector2(at - 3.6, -2.0), Vector2(at - 3.6, -8.0), Vector2(at - 2.8, -12.0), Vector2(at + 1.2, -8.0), Vector2(at + 3.6, -3.4)]), inner, inner.darkened(0.12))
			_mesh.add_plain(bone, HeroMesh.lock(Vector2(at - 4.0, -0.5), Vector2(at - 2.0, -4.0), Vector2(at + 0.4, -7.5), 3.6, 1.0), WHITE, color.lightened(0.5))
		HeroDefinition.Ears.FOX:
			_mesh.add(bone, HeroMesh.smooth([Vector2(at - 7.0, 2.0), Vector2(at - 7.0, -10.0), Vector2(at - 3.8, -22.0), Vector2(at + 3.6, -13.0), Vector2(at + 7.5, -2.0), Vector2(at + 1.0, 2.0)]), color)
			_mesh.add_plain(bone, HeroMesh.smooth([Vector2(at - 5.6, -13.0), Vector2(at - 3.8, -21.2), Vector2(at + 1.6, -15.0), Vector2(at - 1.6, -14.2)]), color.darkened(0.62), color.darkened(0.45))
			_mesh.add_plain(bone, HeroMesh.smooth([Vector2(at - 3.8, -2.0), Vector2(at - 3.6, -9.0), Vector2(at - 1.8, -13.0), Vector2(at + 2.0, -8.0), Vector2(at + 4.0, -3.4)]), Color("ffe9d6"), WHITE)
		HeroDefinition.Ears.BUNNY:
			var lean: float = 0.14 if is_far else -0.24
			_mesh.add(bone, OrganicShape.ellipse(Vector2(at - 1.0, -15.0).rotated(lean), Vector2(4.8, 16.5), lean, 24), color)
			_mesh.add_plain(bone, OrganicShape.ellipse(Vector2(at - 0.4, -14.5).rotated(lean), Vector2(2.3, 12.4), lean, 20), inner, inner.lightened(0.35))
		HeroDefinition.Ears.BEAR:
			_mesh.add(bone, OrganicShape.ellipse(Vector2(at - 1.0, -6.5), Vector2(6.4, 6.4), 0.0, 20), color)
			_mesh.add_plain(bone, OrganicShape.ellipse(Vector2(at - 0.4, -6.0), Vector2(3.6, 3.6), 0.0, 14), Color("e8a98c"), Color("c98468"))
