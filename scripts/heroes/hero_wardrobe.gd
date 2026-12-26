class_name HeroWardrobe
extends RefCounted
## Draws the body and the clothes of a hero. Used once, when a rig is built.

const WHITE := Color("fffdf8")
const STEEL := Color("c6d2ea")
const TORSO: int = HeroRig.Bone.TORSO

var _rig: HeroRig
var _mesh: HeroMesh
var _hero: HeroDefinition


func _init(rig: HeroRig, mesh: HeroMesh) -> void:
	_rig = rig
	_mesh = mesh
	_hero = rig.hero


func add_behind() -> void:
	var color: Color = _hero.cloth_color
	match _hero.cloth:
		HeroDefinition.Cloth.CAPE:
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.TORSO, Vector2(-2.0, -18.0), 33.0, Vector3(9.0, 17.0, 26.0), color, HeroMesh.dim(color, 0.55), 0.85, 0.1))
		HeroDefinition.Cloth.SCARF:
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.TORSO, Vector2(-4.0, -20.0), 27.0, Vector3(4.0, 7.0, 6.0), HeroMesh.dim(color, 0.4), color, 1.25, 0.3))
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.TORSO, Vector2(-4.0, -19.0), 19.0, Vector3(4.0, 6.5, 6.0), color, color.lightened(0.18), 1.0, 0.1))
		HeroDefinition.Cloth.WINGS:
			_add_wing(HeroRig.Bone.WING_FAR, 0.3)
			_add_wing(HeroRig.Bone.WING_NEAR, 0.0)
		HeroDefinition.Cloth.DRAGON_WINGS:
			_add_dragon_wing(HeroRig.Bone.WING_FAR, 0.6)
			_add_dragon_wing(HeroRig.Bone.WING_NEAR, 0.0)
	_add_tail()


func add_arm(upper: int, fore: int, is_far: bool) -> void:
	var outfit: HeroDefinition.Outfit = _hero.outfit
	var sleeve: Color = _hero.top
	var lower: Color = _hero.skin
	var hand: Color = _hero.skin
	if outfit == HeroDefinition.Outfit.ARMOR:
		sleeve = _hero.top
		lower = STEEL
		hand = _hero.bottom
	elif outfit != HeroDefinition.Outfit.TUNIC and outfit != HeroDefinition.Outfit.DRESS:
		lower = sleeve
		if _hero.hat == HeroDefinition.Hat.SPACE or _hero.hat == HeroDefinition.Hat.ROBOT:
			hand = _hero.trim
	if is_far:
		sleeve = HeroMesh.dim(sleeve, 0.75)
		lower = HeroMesh.dim(lower, 0.6)
		hand = HeroMesh.dim(hand, 0.6)
	var trim: Color = HeroMesh.dim(_hero.trim, 0.6) if is_far else _hero.trim
	var upper_shape: PackedVector2Array = HeroMesh.limb(HeroRig.UPPER_ARM, 3.5, 3.1, 2.7)
	var fore_shape: PackedVector2Array = HeroMesh.limb(HeroRig.FOREARM - 1.0, 2.7, 2.5, 2.0)
	var end: float = HeroRig.FOREARM
	# A relaxed fist with a thumb.
	var fist: PackedVector2Array = HeroMesh.smooth([Vector2(-2.4, end - 1.6), Vector2(2.2, end - 1.8), Vector2(3.4, end + 1.0), Vector2(2.2, end + 3.8), Vector2(-1.4, end + 4.0), Vector2(-3.2, end + 1.4)])
	var thumb: PackedVector2Array = OrganicShape.ellipse(Vector2(2.4, end + 0.8), Vector2(1.2, 2.0), 0.35, 10)
	_mesh.add_edge(upper, upper_shape, sleeve)
	_mesh.add_edge(fore, fore_shape, lower)
	_mesh.add_edge(fore, fist, hand)
	_mesh.add_shaded(fore, fore_shape, lower, 0.6)
	_mesh.add_shaded(fore, fist, hand, 0.6)
	_mesh.add_plain(fore, thumb, hand.lightened(0.14), hand)
	_mesh.add_shaded(upper, upper_shape, sleeve, 0.7)
	match outfit:
		HeroDefinition.Outfit.ARMOR:
			_mesh.add(fore, HeroMesh.smooth([Vector2(-3.4, 1.0), Vector2(3.4, 1.0), Vector2(3.0, end - 1.4), Vector2(-3.0, end - 1.4)]), lower, 0.8)
			_mesh.add_plain(fore, _box(3.2, end - 2.8, end - 1.2), trim, trim.darkened(0.15))
			for plate: Vector2 in [Vector2(4.6, 3.4), Vector2(0.4, 5.4)]:
				_mesh.add(upper, OrganicShape.ellipse(Vector2(0.0, plate.x), Vector2(plate.y, 3.6), 0.0, 18), HeroMesh.dim(STEEL, 0.6) if is_far else STEEL, 0.9)
			_mesh.add_plain(upper, OrganicShape.ellipse(Vector2(0.0, 0.8), Vector2(1.6, 1.6), 0.0, 10), trim, trim.darkened(0.2))
		HeroDefinition.Outfit.DRESS:
			_mesh.add(upper, HeroMesh.smooth([Vector2(-3.4, -3.0), Vector2(3.4, -3.0), Vector2(5.6, 1.4), Vector2(3.4, 5.4), Vector2(-3.4, 5.4), Vector2(-5.6, 1.4)]), sleeve.lightened(0.08))
			_mesh.add_plain(upper, _box(3.5, 4.2, 5.6), trim, trim.darkened(0.12))
			_mesh.add_plain(fore, _box(2.3, end - 2.6, end - 1.2), trim, trim.darkened(0.12))
		HeroDefinition.Outfit.KIMONO:
			_mesh.add(fore, HeroMesh.smooth([Vector2(-3.0, -1.4), Vector2(3.0, -1.4), Vector2(5.4, 4.0), Vector2(7.2, end - 1.0), Vector2(0.0, end + 0.2), Vector2(-7.2, end - 1.0), Vector2(-5.4, 4.0)]), sleeve)
			_mesh.add_plain(fore, HeroMesh.smooth([Vector2(-7.0, end - 2.8), Vector2(0.0, end - 1.8), Vector2(7.0, end - 2.8), Vector2(7.2, end - 1.0), Vector2(0.0, end + 0.2), Vector2(-7.2, end - 1.0)]), trim, trim.darkened(0.12))
		HeroDefinition.Outfit.TUNIC:
			_mesh.add_plain(upper, _box(2.9, HeroRig.UPPER_ARM - 1.6, HeroRig.UPPER_ARM + 0.8), trim, trim.darkened(0.12))
			_mesh.add_shaded(fore, HeroMesh.smooth([Vector2(-2.7, end - 5.4), Vector2(2.7, end - 5.4), Vector2(2.5, end - 1.4), Vector2(-2.5, end - 1.4)]), HeroMesh.dim(_hero.shoes, 0.6) if is_far else _hero.shoes, 0.5)
		_:
			_mesh.add_shaded(fore, HeroMesh.smooth([Vector2(-3.3, end - 4.8), Vector2(3.3, end - 4.8), Vector2(3.0, end - 1.4), Vector2(-3.0, end - 1.4)]), trim, 0.5)
			if outfit == HeroDefinition.Outfit.SUIT:
				_mesh.add_plain(upper, OrganicShape.ellipse(Vector2(0.0, 0.6), Vector2(1.9, 1.9), 0.0, 12), trim.lightened(0.3), trim)


func add_leg(thigh: int, is_far: bool) -> void:
	var cloth: Color = HeroMesh.dim(_hero.bottom, 0.8) if is_far else _hero.bottom
	var shoe: Color = HeroMesh.dim(_hero.shoes, 0.8) if is_far else _hero.shoes
	var trim: Color = HeroMesh.dim(_hero.trim, 0.6) if is_far else _hero.trim
	var shin: int = thigh + 1
	var foot: int = thigh + 2
	var end: float = HeroRig.SHIN
	var thigh_shape: PackedVector2Array = HeroMesh.limb(HeroRig.THIGH, 4.5, 4.1, 3.3)
	var shin_shape: PackedVector2Array = HeroMesh.limb(end - 1.0, 3.3, 3.2, 2.3)
	var is_dainty: bool = _hero.wears_long_skirt()
	var high: float = 4.2 if is_dainty else 8.0
	var boot: PackedVector2Array = HeroMesh.smooth([Vector2(-3.7, end - high), Vector2(0.0, end - high + 0.8), Vector2(3.7, end - high), Vector2(3.1, end - 2.0), Vector2(3.0, end + 1.0), Vector2(-2.8, end + 1.0), Vector2(-3.0, end - 2.0)])
	var toe: PackedVector2Array = HeroMesh.smooth([Vector2(-3.8, -2.6), Vector2(1.4, -3.6), Vector2(5.4, -2.0), Vector2(9.0, 0.6), Vector2(9.4, 3.0), Vector2(4.0, 3.5), Vector2(-3.8, 3.5), Vector2(-4.4, 0.6)])
	_mesh.add_edge(thigh, thigh_shape, cloth)
	_mesh.add_edge(shin, shin_shape, cloth)
	_mesh.add_edge(shin, boot, shoe)
	_mesh.add_edge(foot, toe, shoe)
	_mesh.add_shaded(thigh, thigh_shape, cloth, 0.8)
	_mesh.add_shaded(shin, shin_shape, cloth, 0.6)
	_mesh.add_shaded(foot, toe, shoe, 0.7)
	_mesh.add_shaded(shin, boot, shoe, 0.7)
	_mesh.add_plain(foot, HeroMesh.smooth([Vector2(-4.4, 2.4), Vector2(3.0, 2.2), Vector2(9.6, 2.2), Vector2(9.2, 4.0), Vector2(3.0, 3.8), Vector2(-4.2, 4.0)]), HeroMesh.ink(shoe).lightened(0.18), HeroMesh.ink(shoe))
	_mesh.add_plain(foot, OrganicShape.ellipse(Vector2(5.6, -0.4), Vector2(1.8, 0.8), 0.45, 10), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.3))
	# A turned down cuff on boots, a small bow on dainty shoes.
	if is_dainty:
		_mesh.add_plain(foot, OrganicShape.ellipse(Vector2(2.6, -2.6), Vector2(2.0, 1.2), 0.3, 10), trim.lightened(0.15), trim)
	else:
		_mesh.add(shin, HeroMesh.smooth([Vector2(-4.2, end - high - 1.4), Vector2(0.0, end - high - 0.6), Vector2(4.2, end - high - 1.4), Vector2(3.9, end - high + 1.4), Vector2(0.0, end - high + 2.2), Vector2(-3.9, end - high + 1.4)]), trim, 0.8)


func add_torso() -> void:
	var color: Color = STEEL if _hero.outfit == HeroDefinition.Outfit.ARMOR else _hero.top
	var waist: float = 5.4 if _hero.has_lashes else 6.2
	# The neck, a chest that is a little forward, and a waist.
	_add_neck()
	var body: PackedVector2Array = HeroMesh.smooth([Vector2(-6.4, 3.0), Vector2(-waist, -6.0), Vector2(-7.2, -14.5), Vector2(-5.4, -19.4), Vector2(0.0, -20.4), Vector2(5.4, -19.4),
			Vector2(7.8, -14.0), Vector2(waist + 0.4, -6.0), Vector2(6.6, 3.0), Vector2(0.0, 5.0)])
	_mesh.add(TORSO, body, color)
	match _hero.outfit:
		HeroDefinition.Outfit.ARMOR:
			_mesh.add_plain(TORSO, HeroMesh.lock(Vector2(-4.6, -8.0), Vector2(-5.4, -15.0), Vector2(1.0, -18.4), 1.2, 2.2), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.3))
			_mesh.add_plain(TORSO, HeroMesh.lock(Vector2(1.8, -19.0), Vector2(3.4, -12.0), Vector2(1.8, -6.0), 0.7, 0.7), HeroMesh.dim(STEEL, 1.0), HeroMesh.dim(STEEL, 1.0))
			_mesh.add(TORSO, HeroMesh.smooth([Vector2(2.0, -17.2), Vector2(5.6, -13.4), Vector2(2.4, -9.0), Vector2(-0.8, -13.4)], 3), _hero.trim, 0.8)
			_mesh.add_plain(TORSO, OrganicShape.ellipse(Vector2(2.2, -13.4), Vector2(1.4, 1.6), 0.0, 10), _hero.cloth_color.lightened(0.4), _hero.cloth_color)
		HeroDefinition.Outfit.COAT:
			_mesh.add_plain(TORSO, HeroMesh.smooth([Vector2(-0.6, -19.8), Vector2(5.0, -19.2), Vector2(6.8, -13.0), Vector2(5.8, -4.0), Vector2(2.0, -4.0), Vector2(1.0, -12.0)]), WHITE, Color("d8d0e4"))
			_mesh.add(TORSO, HeroMesh.smooth([Vector2(-3.0, -20.4), Vector2(1.4, -20.6), Vector2(3.4, -13.0), Vector2(1.6, -7.0), Vector2(-1.6, -13.0)]), _hero.top.lightened(0.14), 0.8)
			for y: float in [-14.0, -10.6]:
				_mesh.add_plain(TORSO, OrganicShape.ellipse(Vector2(-1.4 - y * 0.02, y), Vector2(1.0, 1.0), 0.0, 8), _hero.trim.lightened(0.3), _hero.trim)
			_mesh.add(TORSO, HeroMesh.smooth([Vector2(2.0, -20.6), Vector2(6.4, -20.0), Vector2(5.4, -16.0), Vector2(2.6, -16.4)]), _hero.trim, 0.7)
		HeroDefinition.Outfit.SUIT:
			_mesh.add_plain(TORSO, HeroMesh.smooth([Vector2(-1.4, -20.0), Vector2(4.6, -19.6), Vector2(6.0, -12.0), Vector2(4.6, 2.0), Vector2(0.4, 3.6), Vector2(-1.4, -8.0)]), _hero.top.lightened(0.16), _hero.top.lightened(0.04))
			_mesh.add_plain(TORSO, HeroMesh.lock(Vector2(-1.8, -20.0), Vector2(-0.4, -10.0), Vector2(-0.4, 3.0), 1.4, 0.8), _hero.trim, _hero.trim.darkened(0.15))
			_mesh.add(TORSO, OrganicShape.ellipse(Vector2(3.0, -13.4), Vector2(2.7, 2.7), 0.0, 16), _hero.trim, 0.8)
			_mesh.add_plain(TORSO, OrganicShape.ellipse(Vector2(3.0, -13.4), Vector2(1.5, 1.5), 0.0, 12), WHITE, _hero.trim.lightened(0.5))
		HeroDefinition.Outfit.KIMONO:
			for side: int in 2:
				var collar: PackedVector2Array = OrganicShape.tapered(Vector2(-3.4 + side * 8.0, -20.4), Vector2(1.0 + side * 1.6, -16.0), Vector2(5.4 - side * 7.4, -7.6), 2.8, 2.6, 6)
				_mesh.add(TORSO, collar, WHITE if side == 0 else _hero.trim, 0.7)
		_:
			_mesh.add_plain(TORSO, HeroMesh.smooth([Vector2(-1.6, -20.2), Vector2(5.4, -19.6), Vector2(3.0, -14.4)], 3), HeroMesh.dim(_hero.skin, 0.25), _hero.skin)
			_mesh.add(TORSO, OrganicShape.tapered(Vector2(-3.2, -20.4), Vector2(0.4, -17.6), Vector2(2.9, -13.4), 2.6, 1.8, 6), _hero.trim, 0.7)
			_mesh.add(TORSO, OrganicShape.tapered(Vector2(6.4, -19.2), Vector2(5.0, -16.4), Vector2(2.9, -13.4), 2.0, 1.8, 6), _hero.trim, 0.7)
			if _hero.outfit == HeroDefinition.Outfit.DRESS:
				_mesh.add(TORSO, OrganicShape.ellipse(Vector2(3.0, -13.0), Vector2(1.7, 2.0), 0.0, 12), _hero.hat_color, 0.7)


func add_belt() -> void:
	var trim: Color = _hero.trim
	if _hero.outfit == HeroDefinition.Outfit.KIMONO:
		_mesh.add(TORSO, HeroMesh.smooth([Vector2(-11.0, -11.0), Vector2(-7.0, -8.0), Vector2(-7.0, -5.0), Vector2(-11.6, -1.0), Vector2(-14.0, -6.0)]), _hero.cloth_color)
		_mesh.add(TORSO, HeroMesh.smooth([Vector2(-6.4, -10.0), Vector2(0.0, -10.8), Vector2(6.8, -10.0), Vector2(6.8, -3.0), Vector2(0.0, -2.4), Vector2(-6.4, -3.0)]), _hero.cloth_color)
		_mesh.add_plain(TORSO, HeroMesh.smooth([Vector2(-6.4, -7.4), Vector2(0.0, -8.0), Vector2(6.8, -7.4), Vector2(6.8, -5.6), Vector2(0.0, -6.0), Vector2(-6.4, -5.6)]), trim, trim.darkened(0.1))
	elif _hero.outfit == HeroDefinition.Outfit.DRESS:
		_mesh.add(TORSO, HeroMesh.smooth([Vector2(-6.0, -7.6), Vector2(0.0, -8.4), Vector2(6.4, -7.6), Vector2(6.4, -4.8), Vector2(0.0, -5.4), Vector2(-6.0, -4.8)]), trim, 0.8)
		for side: float in [-1.0, 1.0]:
			_mesh.add(TORSO, HeroMesh.lock(Vector2(-6.0, -6.0), Vector2(-10.0, -6.0 - side * 5.0), Vector2(-12.0, -5.0 + side * 1.0), 2.0, 3.6), trim, 0.8)
	else:
		_mesh.add(TORSO, HeroMesh.smooth([Vector2(-6.6, -7.4), Vector2(0.0, -8.0), Vector2(6.8, -7.4), Vector2(6.8, -3.8), Vector2(0.0, -4.2), Vector2(-6.6, -3.8)]), _hero.shoes, 0.8)
		_mesh.add(TORSO, HeroMesh.smooth([Vector2(1.0, -8.0), Vector2(5.0, -8.0), Vector2(5.0, -3.4), Vector2(1.0, -3.4)]), trim, 0.7)
		_mesh.add_plain(TORSO, OrganicShape.ellipse(Vector2(3.0, -5.7), Vector2(0.9, 1.1), 0.0, 8), _hero.shoes, _hero.shoes)
		if _hero.outfit == HeroDefinition.Outfit.TUNIC or _hero.outfit == HeroDefinition.Outfit.COAT:
			_mesh.add(TORSO, HeroMesh.smooth([Vector2(-5.8, -5.0), Vector2(-1.8, -5.0), Vector2(-1.6, 0.0), Vector2(-3.8, 1.4), Vector2(-6.0, 0.0)]), _hero.shoes.lightened(0.1), 0.8)
			_mesh.add_plain(TORSO, OrganicShape.ellipse(Vector2(-3.8, -2.2), Vector2(0.9, 0.9), 0.0, 8), trim.lightened(0.2), trim)
	var color: Color = _hero.cloth_color
	if _hero.cloth == HeroDefinition.Cloth.SCARF:
		_mesh.add(TORSO, HeroMesh.smooth([Vector2(-8.2, -19.4), Vector2(-3.0, -23.0), Vector2(4.0, -23.0), Vector2(8.6, -20.0), Vector2(7.0, -15.6), Vector2(0.0, -14.4), Vector2(-7.2, -15.8)]), color)
		for fold: float in [0.0, 2.8]:
			_mesh.add_plain(TORSO, OrganicShape.tapered(Vector2(-6.0, -18.6 + fold), Vector2(1.0, -16.4 + fold), Vector2(7.4, -19.4 + fold), 0.4, 0.7, 7), HeroMesh.dim(color, 0.9), HeroMesh.dim(color, 0.9))
	elif _hero.cloth == HeroDefinition.Cloth.CAPE:
		_mesh.add(TORSO, HeroMesh.smooth([Vector2(-8.6, -17.4), Vector2(-4.0, -21.6), Vector2(3.0, -21.8), Vector2(8.0, -18.6), Vector2(4.6, -16.2), Vector2(-5.0, -13.6)]), color)
		_mesh.add(TORSO, OrganicShape.ellipse(Vector2(5.0, -17.4), Vector2(2.7, 2.7), 0.0, 14), trim, 0.8)
		_mesh.add_plain(TORSO, OrganicShape.ellipse(Vector2(5.0, -17.4), Vector2(1.4, 1.4), 0.0, 10), color.lightened(0.6), color)


func _add_neck() -> void:
	_mesh.add(TORSO, HeroMesh.smooth([Vector2(-2.6, -24.0), Vector2(2.8, -24.0), Vector2(3.2, -18.0), Vector2(-3.0, -18.0)]), HeroMesh.dim(_hero.skin, 0.45))


func _add_tail() -> void:
	var color: Color = _hero.hair_color
	match _hero.tail:
		HeroDefinition.Tail.CAT:
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.TAIL, Vector2.ZERO, 36.0, Vector3(4.0, 5.0, 3.0), color, color.lightened(0.3), 0.2, 0.7, 2.1))
		HeroDefinition.Tail.FOX:
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.TAIL, Vector2.ZERO, 37.0, Vector3(4.0, 17.0, 0.5), color, WHITE, 0.25, 0.95, 1.1))
		HeroDefinition.Tail.BUNNY:
			var tufts: Array[PackedVector2Array] = []
			for at: Vector2 in [Vector2(-4.0, -3.0), Vector2(-7.4, 0.0), Vector2(-4.4, 3.0), Vector2(-3.0, 0.0)]:
				tufts.append(OrganicShape.ellipse(at, Vector2(3.8, 3.6), 0.0, 14))
			_mesh.add_mass(HeroRig.Bone.TAIL, tufts, WHITE)
		HeroDefinition.Tail.DRAGON:
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.TAIL, Vector2(1.0, 1.0), 40.0, Vector3(10.0, 7.0, 0.6), _hero.cloth_color, _hero.cloth_color.lightened(0.2), 0.16, 0.8, 1.2))


func _add_wing(bone: int, dark: float) -> void:
	var tint: Color = HeroMesh.dim(_hero.cloth_color, dark)
	for wing: Array in [[Vector2(0.0, 0.0), Vector2(-9.0, -20.0), Vector2(-24.0, -33.0), Vector2(-34.0, -27.0), Vector2(-30.0, -13.0), Vector2(-15.0, -1.0)],
			[Vector2(0.0, 1.0), Vector2(-14.0, -1.0), Vector2(-25.0, 8.0), Vector2(-23.0, 17.0), Vector2(-13.0, 16.0), Vector2(-4.0, 8.0)]]:
		var points := PackedVector2Array(wing)
		var shape: PackedVector2Array = HeroMesh.smooth(points)
		_mesh.add_edge(bone, shape, tint, 1.0)
		_mesh.add_plain(bone, shape, tint.lightened(0.62), tint)
		_mesh.add_crescent(bone, shape, Vector2(1.6, 1.8), Color(_hero.hat_color.lightened(0.3), 0.55))
		_mesh.add_plain(bone, Transform2D(0.0, Vector2.ONE * 0.6, 0.0, Vector2(-4.0, -1.0)) * shape, Color(1, 1, 1, 0.6), Color(1, 1, 1, 0.12))
		for vein: int in [1, 2, 3, 4]:
			_mesh.add_plain(bone, OrganicShape.tapered(Vector2(-1.0, 0.0), points[vein] * 0.45 + Vector2(1.0, 1.0), points[vein] * 0.82, 0.8, 0.3, 5), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.75))


func _add_dragon_wing(bone: int, dark: float) -> void:
	var skin: Color = HeroMesh.dim(_hero.trim, dark)
	var bones: Color = HeroMesh.dim(_hero.cloth_color, dark)
	var tips: Array[Vector2] = [Vector2(-33.0, -24.0), Vector2(-33.0, -6.0), Vector2(-22.0, 7.0)]
	var wrist := Vector2(-13.0, -28.0)
	_mesh.add(bone, HeroMesh.smooth([Vector2(0.0, 0.0), Vector2(-5.0, -16.0), wrist, Vector2(-24.0, -28.0), tips[0], Vector2(-27.0, -14.0), tips[1], Vector2(-22.0, -3.0), tips[2], Vector2(-11.0, 2.0)], 3), skin)
	for tip: Vector2 in tips:
		_mesh.add_plain(bone, OrganicShape.tapered(wrist, (wrist + tip) * 0.5 + Vector2(-1.0, -2.0), tip, 2.0, 0.8, 6), bones, bones)
	_mesh.add(bone, OrganicShape.tapered(Vector2(1.0, 1.0), Vector2(-3.0, -16.0), wrist, 4.2, 2.8, 8), bones, 0.9)
	_mesh.add(bone, HeroMesh.lock(wrist + Vector2(1.0, 1.0), wrist + Vector2(-1.0, -5.0), wrist + Vector2(3.0, -8.0), 2.6, 0.4), WHITE, 0.7)


func _box(half: float, from: float, to: float) -> PackedVector2Array:
	return [Vector2(-half, from), Vector2(half, from), Vector2(half, to), Vector2(-half, to)]
