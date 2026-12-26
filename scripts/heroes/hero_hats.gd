class_name HeroHats
extends RefCounted
## Draws what a hero wears on the head. Used once, when a rig is built.

const WHITE := Color("fffdf8")
const INK := Color("2c1c3c")
const HEAD: int = HeroRig.Bone.HEAD

var _rig: HeroRig
var _mesh: HeroMesh
var _hero: HeroDefinition


func _init(rig: HeroRig, mesh: HeroMesh) -> void:
	_rig = rig
	_mesh = mesh
	_hero = rig.hero


func add() -> void:
	var color: Color = _hero.hat_color
	var trim: Color = _hero.trim
	match _hero.hat:
		HeroDefinition.Hat.SPROUT:
			_mesh.add(HEAD, OrganicShape.tapered(Vector2(-1.0, -18.0), Vector2(-2.0, -24.0), Vector2(0.0, -29.0), 3.0, 1.8, 6), color.darkened(0.2))
			_add_leaf(Vector2(0.0, -28.0), Vector2(9.0, -39.0), Vector2(20.0, -34.0), 9.0, color)
			_add_leaf(Vector2(-0.5, -27.5), Vector2(-8.0, -36.0), Vector2(-16.0, -31.0), 7.5, color.darkened(0.08))
		HeroDefinition.Hat.WIZARD:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-14.0, -11.0), Vector2(-10.5, -24.0), Vector2(-14.0, -36.0), Vector2(-23.0, -40.0), Vector2(-14.0, -44.0), Vector2(-3.0, -39.0), Vector2(6.0, -27.0), Vector2(13.0, -12.0), Vector2(0.0, -9.0)]), color)
			_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(-6.0, -14.0), Vector2(-3.0, -26.0), Vector2(-9.0, -36.0), 1.6, 1.8), Color(color.lightened(0.35), 0.6), Color(color.lightened(0.35), 0.3))
			_mesh.add_plain(HEAD, HeroMesh.smooth([Vector2(-14.2, -15.0), Vector2(0.0, -17.6), Vector2(12.4, -16.0), Vector2(13.8, -11.0), Vector2(0.0, -11.6), Vector2(-14.6, -10.0)]), trim, trim.darkened(0.2))
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-27.0, -4.5), Vector2(-14.0, -11.0), Vector2(0.0, -13.4), Vector2(14.0, -12.6), Vector2(26.0, -9.5), Vector2(12.0, -8.6), Vector2(-6.0, -7.6)]), color.lightened(0.06))
			_mesh.add_plain(HEAD, _star(Vector2(0.0, -24.0), 4.6), trim.lightened(0.45), trim)
			for spark: Vector2 in [Vector2(-6.0, -31.0), Vector2(-9.0, -20.0), Vector2(5.4, -20.0)]:
				_mesh.add_plain(HEAD, _star(spark, 1.7), trim.lightened(0.5), trim.lightened(0.2))
			_mesh.add(HEAD, OrganicShape.ellipse(Vector2(-23.0, -39.5), Vector2(2.6, 2.6), 0.0, 12), trim)
		HeroDefinition.Hat.CROWN:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-9.5, -15.0), Vector2(-11.5, -26.0), Vector2(-5.5, -20.5), Vector2(1.0, -30.0), Vector2(6.0, -20.8), Vector2(13.0, -25.0), Vector2(11.0, -14.6), Vector2(1.0, -13.0)], 3), color)
			for tip: Vector2 in [Vector2(-11.6, -26.6), Vector2(1.0, -30.6), Vector2(13.2, -25.6)]:
				_mesh.add(HEAD, OrganicShape.ellipse(tip, Vector2(2.0, 2.0), 0.0, 12), WHITE, 0.9)
			_add_gem(Vector2(1.0, -19.0), Vector2(2.6, 3.4), Color("ff5f9e"))
			_add_gem(Vector2(-6.0, -17.6), Vector2(1.6, 1.8), Color("6fd0ff"))
			_add_gem(Vector2(7.8, -17.4), Vector2(1.6, 1.8), Color("6fd0ff"))
		HeroDefinition.Hat.KNIGHT:
			_add_knight_helmet(color)
		HeroDefinition.Hat.HEADBAND:
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, Vector2(-16.0, -8.0), 21.0, Vector3(3.0, 5.0, 1.0), color.darkened(0.1), color, 1.0, 0.85))
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, Vector2(-16.0, -7.0), 25.0, Vector3(3.0, 5.4, 1.0), color, color.lightened(0.12), 1.15, 0.5))
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-18.4, -5.6), Vector2(-17.4, -10.0), Vector2(0.0, -14.2), Vector2(15.4, -10.6), Vector2(16.0, -6.6), Vector2(0.0, -9.6)]), color)
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(1.6, -13.8), Vector2(9.6, -13.0), Vector2(10.0, -8.6), Vector2(1.8, -9.4)]), Color("dfe7f7"), 0.8)
			_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(4.0, -10.4), Vector2(5.0, -13.4), Vector2(8.4, -11.6), 0.8, 0.8), Color("5b6a8f"), Color("5b6a8f"))
		HeroDefinition.Hat.PIRATE:
			_add_pirate_hat(color)
		HeroDefinition.Hat.STRAW:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-13.0, -10.0), Vector2(-11.5, -22.0), Vector2(-3.0, -27.6), Vector2(7.0, -26.4), Vector2(12.6, -20.0), Vector2(14.0, -10.0), Vector2(0.0, -8.4)]), color)
			for row: float in [-24.0, -20.6]:
				_mesh.add_plain(HEAD, OrganicShape.tapered(Vector2(-10.6, row + 2.6), Vector2(1.0, row - 1.4), Vector2(11.6, row + 2.0), 0.6, 0.6, 8), HeroMesh.dim(color, 0.7), HeroMesh.dim(color, 0.7))
			_mesh.add_plain(HEAD, HeroMesh.smooth([Vector2(-13.0, -15.4), Vector2(0.0, -17.6), Vector2(13.4, -16.0), Vector2(14.0, -11.0), Vector2(0.0, -12.0), Vector2(-13.4, -10.0)]), _hero.cloth_color, _hero.cloth_color.darkened(0.2))
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-28.0, -3.4), Vector2(-14.0, -10.8), Vector2(0.0, -13.0), Vector2(14.0, -12.0), Vector2(28.0, -7.4), Vector2(12.0, -8.0), Vector2(-6.0, -7.0)]), color.lightened(0.06))
			_add_flower(Vector2(-9.0, -13.6), 3.0, WHITE)
			_add_flower(Vector2(-14.0, -11.4), 2.2, Color("ffd36b"))
		HeroDefinition.Hat.FLOWERS:
			for index: int in 7:
				var leaf: Vector2 = Vector2(0.0, -1.0) + Vector2.from_angle(PI * (1.06 + 0.135 * index)) * Vector2(18.4, 16.6)
				_mesh.add(HEAD, OrganicShape.ellipse(leaf, Vector2(4.4, 2.0), index * 0.7, 12), Color("5fb56a"), 0.8)
			var petals: Array[Color] = [color, WHITE, _hero.trim, color, WHITE, color]
			for index: int in 6:
				_add_flower(Vector2(0.0, -1.0) + Vector2.from_angle(PI * (1.1 + 0.152 * index)) * Vector2(17.6, 16.0), 3.0 + 0.8 * float(index % 3 == 0), petals[index])
		HeroDefinition.Hat.SPACE:
			_add_space_helmet(color)
		HeroDefinition.Hat.VIKING:
			for side: float in [-1.0, 1.0]:
				var horn: PackedVector2Array = OrganicShape.tapered(Vector2(side * 13.0, -16.0), Vector2(side * 27.0, -16.0), Vector2(side * 23.0, -34.0), 8.4, 0.8, 12)
				_mesh.add(HEAD, horn, Color("fff0d2"))
				for ring: float in [15.4, 18.0]:
					_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(side * ring, -17.0), Vector2(0.8, 4.0), side * 0.2, 10), Color("cfae7c"), Color("a98556"))
			var dome: PackedVector2Array = HeroMesh.arc(Vector2(0.0, -8.0), Vector2(17.6, 17.0), PI, TAU, 20)
			_mesh.add(HEAD, dome, color)
			_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(-7.0, -17.4), Vector2(4.6, 2.2), -0.6, 14), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.3))
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-1.4, -24.6), Vector2(2.0, -25.4), Vector2(5.2, -24.0), Vector2(5.0, -9.0), Vector2(-0.6, -9.0)]), _hero.trim, 0.9)
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-18.8, -12.0), Vector2(0.0, -13.4), Vector2(18.2, -12.4), Vector2(18.2, -7.0), Vector2(0.0, -8.0), Vector2(-18.8, -6.6)]), _hero.trim)
			for x: float in [-14.0, -8.0, 8.0, 14.0]:
				_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(x, -9.8), Vector2(1.1, 1.1), 0.0, 8), WHITE, _hero.trim.darkened(0.3))
		HeroDefinition.Hat.HOOD:
			var hood: PackedVector2Array = HeroMesh.arc(Vector2(-1.0, -0.5), Vector2(19.0, 19.5), PI * 0.68, PI * 1.93, 22)
			hood.append_array([Vector2(12.0, -10.0), Vector2(1.0, -13.0), Vector2(-9.0, -7.0), Vector2(-10.0, 4.0), Vector2(-5.0, 12.0)])
			_mesh.add(HEAD, hood, color)
		HeroDefinition.Hat.BOW:
			_add_bow(Vector2(-7.0, -18.5), 1.15, color)
		HeroDefinition.Hat.GOGGLES:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-19.0, -7.0), Vector2(-17.0, -12.4), Vector2(0.0, -17.0), Vector2(16.4, -12.6), Vector2(16.4, -8.6), Vector2(0.0, -12.0)]), color)
			for x: float in [-3.0, 9.0]:
				_mesh.add(HEAD, OrganicShape.ellipse(Vector2(x, -14.4), Vector2(6.4, 5.8), 0.0, 20), _hero.trim)
				_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(x, -14.4), Vector2(4.6, 4.1), 0.0, 18), Color("d6f8ff"), Color("3590d4"))
				_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(x - 3.2, -14.0), Vector2(x - 2.4, -17.2), Vector2(x + 1.0, -17.4), 1.2, 1.2), Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.8))
		HeroDefinition.Hat.TIARA:
			_mesh.add(HEAD, HeroMesh.smooth([Vector2(-10.0, -14.6), Vector2(-7.0, -20.0), Vector2(-2.6, -18.6), Vector2(2.6, -27.0), Vector2(6.6, -18.4), Vector2(11.4, -18.6), Vector2(13.0, -12.4), Vector2(2.0, -14.4)], 3), color, 0.9)
			_add_shell(Vector2(2.6, -18.4), 5.0, Color("ffb3c9"))
			for pearl: Vector2 in [Vector2(-9.4, -14.4), Vector2(-6.0, -15.8), Vector2(9.6, -15.2), Vector2(12.6, -12.8)]:
				_mesh.add(HEAD, OrganicShape.ellipse(pearl, Vector2(1.7, 1.7), 0.0, 10), WHITE, 0.7)
		HeroDefinition.Hat.TURBAN:
			_add_turban(color)
		HeroDefinition.Hat.HORNS:
			for side: int in 2:
				var x: float = 9.5 - side * 17.0
				var horn: PackedVector2Array = OrganicShape.tapered(Vector2(x, -14.0), Vector2(x - 1.0, -25.0), Vector2(x - 10.0, -31.0), 7.4, 0.7, 12)
				_mesh.add(HEAD, horn, color.darkened(0.12) if side == 0 else color)
				for ring: float in [0.22, 0.42, 0.6]:
					var at: Vector2 = Vector2(x, -14.0).lerp(Vector2(x - 1.0, -25.0), ring).lerp(Vector2(x - 1.0, -25.0).lerp(Vector2(x - 10.0, -31.0), ring), ring)
					_mesh.add_plain(HEAD, OrganicShape.ellipse(at, Vector2(3.0 * (1.0 - ring) + 0.6, 0.6), -ring * 0.9, 8), HeroMesh.dim(color, 0.8), HeroMesh.dim(color, 0.8))
		HeroDefinition.Hat.COMB:
			_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, Vector2(-15.0, -12.0), 15.0, Vector3(1.4, 2.4, 2.0), _hero.trim, _hero.trim.lightened(0.2), 0.8, 0.1))
			for stick: Vector2 in [Vector2(-26.0, -24.0), Vector2(-28.0, -17.0)]:
				_mesh.add(HEAD, OrganicShape.tapered(Vector2(-10.0, -14.0), (stick + Vector2(-10.0, -14.0)) * 0.5, stick, 1.4, 1.8, 4), _hero.trim, 0.8)
				_mesh.add(HEAD, OrganicShape.ellipse(stick, Vector2(2.0, 2.0), 0.0, 12), color, 0.8)
			_add_flower(Vector2(-11.0, -14.5), 4.6, color)
			_add_flower(Vector2(-16.4, -9.0), 3.2, color.lightened(0.45))
			_add_flower(Vector2(-4.4, -18.0), 3.0, color.lightened(0.45))


func add_robot_head() -> void:
	var metal: Color = _hero.skin
	_mesh.add(HEAD, OrganicShape.tapered(Vector2(0.0, -15.0), Vector2(1.0, -20.0), Vector2(0.0, -25.0), 3.0, 1.8, 5), HeroMesh.dim(metal, 0.5))
	_mesh.add(HEAD, OrganicShape.ellipse(Vector2(0.0, -27.0), Vector2(3.8, 3.8), 0.0, 16), _hero.hat_color)
	_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(-1.0, -28.4), Vector2(1.2, 0.9), 0.0, 8), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.9))
	var shell: PackedVector2Array = HeroMesh.smooth([Vector2(-17.0, 0.0), Vector2(-15.0, -12.0), Vector2(0.0, -17.4), Vector2(14.6, -12.4), Vector2(17.4, 0.0), Vector2(14.0, 11.4), Vector2(0.0, 14.4), Vector2(-14.4, 11.4)])
	_mesh.add(HEAD, shell, metal)
	_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(-13.0, -7.0), Vector2(-9.0, -14.6), Vector2(2.0, -15.0), 1.6, 2.4), Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.5))
	_mesh.add(HEAD, _rounded(Rect2(-9.6, -9.6, 26.0, 19.0), 8.0), Color("1c2a4c"))
	_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(-7.0, 2.0), Vector2(-7.4, -7.6), Vector2(3.0, -7.8), 0.8, 1.8), Color(1, 1, 1, 0.32), Color(1, 1, 1, 0.05))
	_mesh.add(HEAD, OrganicShape.ellipse(Vector2(-15.4, 0.5), Vector2(4.2, 6.4), 0.0, 18), _hero.trim)
	_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(-15.4, 0.5), Vector2(2.0, 3.6), 0.0, 12), _hero.trim.darkened(0.3), _hero.trim.lightened(0.2))
	var glow: Color = _hero.eyes
	for index: int in 2:
		var at := Vector2(-1.0 + index * 10.4, -0.6)
		for halo: float in [2.2, 1.1]:
			_mesh.add_plain(HeroRig.Bone.EYES_OPEN, OrganicShape.ellipse(at, Vector2(2.8 + halo, 4.4 + halo), 0.0, 16), Color(glow, 0.16), Color(glow, 0.16))
		_mesh.add_plain(HeroRig.Bone.EYES_OPEN, OrganicShape.ellipse(at, Vector2(2.8, 4.6), 0.0, 18), glow.lightened(0.75), glow)
		_mesh.add_plain(HeroRig.Bone.EYES_WIDE, OrganicShape.ellipse(at, Vector2(3.6, 5.4), 0.0, 18), glow.lightened(0.75), glow)
		_mesh.add_plain(HeroRig.Bone.EYES_CLOSED, OrganicShape.ellipse(at, Vector2(3.2, 0.8), 0.0, 10), glow, glow)
		_mesh.add_plain(HeroRig.Bone.EYES_HAPPY, OrganicShape.tapered(at + Vector2(-3.4, 1.6), at + Vector2(0.0, -5.0), at + Vector2(3.4, 1.6), 1.8, 1.8, 8), glow, glow)
	_mesh.add_plain(HeroRig.Bone.MOUTH_SMILE, OrganicShape.tapered(Vector2(2.2, 4.6), Vector2(4.2, 7.4), Vector2(6.2, 4.6), 1.1, 1.1, 6), glow, glow)
	_mesh.add_plain(HeroRig.Bone.MOUTH_OPEN, OrganicShape.ellipse(Vector2(4.2, 5.8), Vector2(2.4, 1.8), 0.0, 12), glow, glow)


func _add_knight_helmet(color: Color) -> void:
	var steel := Color("cfdaf0")
	_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, Vector2(1.0, -21.0), 24.0, Vector3(5.0, 9.0, 0.6), color.darkened(0.1), color, 0.45, 1.25))
	_rig.add_ribbon(HeroRibbon.create(HeroRig.Bone.HEAD, Vector2(1.0, -21.5), 31.0, Vector3(5.0, 10.0, 0.6), color, color.lightened(0.15), 0.4, 0.95))
	var shell: PackedVector2Array = HeroMesh.arc(Vector2(-0.5, -1.5), Vector2(19.0, 20.0), PI * 0.8, PI * 1.98, 24)
	shell.append_array([Vector2(13.0, -6.0), Vector2(4.0, -8.6), Vector2(-3.0, -7.0), Vector2(-6.0, 0.0), Vector2(-5.6, 7.0), Vector2(-8.6, 13.0)])
	_mesh.add(HEAD, shell, steel)
	_mesh.add(HEAD, HeroMesh.smooth([Vector2(-5.6, -8.6), Vector2(5.0, -11.4), Vector2(18.0, -9.0), Vector2(18.8, -5.0), Vector2(5.0, -7.6), Vector2(-5.0, -4.6)]), _hero.trim)
	_mesh.add(HEAD, HeroMesh.smooth([Vector2(-1.6, -21.6), Vector2(1.6, -22.6), Vector2(5.0, -21.0), Vector2(6.6, -10.4), Vector2(2.4, -10.6)]), _hero.trim, 0.9)
	_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(-15.0, -6.0), Vector2(-13.0, -15.0), Vector2(-4.0, -18.0), 1.6, 2.6), Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.55))
	_mesh.add(HEAD, OrganicShape.ellipse(Vector2(-10.0, 0.5), Vector2(3.4, 3.4), 0.0, 16), _hero.trim, 0.9)
	_add_gem(Vector2(-10.0, 0.5), Vector2(1.7, 1.7), _hero.cloth_color)


func _add_pirate_hat(color: Color) -> void:
	_mesh.add(HEAD, HeroMesh.lock(Vector2(-8.0, -20.0), Vector2(-19.0, -39.0), Vector2(-33.0, -30.0), 3.0, 8.0, 12), _hero.trim.lightened(0.45))
	_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(-9.0, -21.0), Vector2(-19.0, -36.0), Vector2(-30.0, -31.0), 1.0, 0.7), _hero.trim, _hero.trim)
	_mesh.add(HEAD, HeroMesh.smooth([Vector2(-27.0, -15.0), Vector2(-16.0, -20.0), Vector2(-9.0, -29.0), Vector2(1.0, -32.6), Vector2(10.0, -27.0), Vector2(16.0, -20.0),
			Vector2(26.0, -17.4), Vector2(17.0, -9.4), Vector2(1.0, -11.4), Vector2(-16.0, -7.4)]), color)
	for side: float in [-1.0, 1.0]:
		_mesh.add_plain(HEAD, OrganicShape.tapered(Vector2(side * 25.0, -15.6), Vector2(side * 13.0, -9.4), Vector2(0.4, -12.6), 0.8, 2.6, 10), _hero.trim, _hero.trim.darkened(0.12))
		_mesh.add_plain(HEAD, OrganicShape.tapered(Vector2(1.0 - side * 6.0, -23.6), Vector2(1.0, -20.0), Vector2(1.0 + side * 6.0, -16.4), 1.6, 1.6, 4), WHITE, WHITE)
	_mesh.add_plain(HEAD, HeroMesh.smooth([Vector2(-3.2, -22.6), Vector2(1.0, -26.2), Vector2(5.2, -22.6), Vector2(3.4, -18.6), Vector2(-1.4, -18.6)]), WHITE, Color("d9d2e6"))
	for x: float in [-0.7, 2.7]:
		_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(x, -22.2), Vector2(1.0, 1.2), 0.0, 10), INK, INK)
	_mesh.add(HEAD, OrganicShape.ellipse(Vector2(-9.2, 9.2), Vector2(2.0, 2.0), 0.0, 12), _hero.trim, 0.8)


func _add_space_helmet(color: Color) -> void:
	_mesh.add(HEAD, HeroMesh.smooth([Vector2(-21.0, -4.0), Vector2(-16.0, -5.0), Vector2(-15.0, 8.0), Vector2(-20.0, 7.0)]), _hero.trim)
	for layer: Array in [[4.8, HeroMesh.ink(color), HeroMesh.ink(color)], [2.8, color, HeroMesh.dim(color, 0.6)]]:
		var thick: float = layer[0]
		# Two halves, because a ring cannot be cut into triangles as one outline.
		for half: int in 2:
			var shape: PackedVector2Array = HeroMesh.arc(Vector2(0.6, -1.5), Vector2.ONE * (21.0 + thick * 0.5), PI * half, PI * (half + 1), 20)
			shape.append_array(HeroMesh.arc(Vector2(0.6, -1.5), Vector2.ONE * (21.0 - thick * 0.5), PI * (half + 1), PI * half, 20))
			var top: Color = layer[1]
			var bottom: Color = layer[2]
			_mesh.add_plain(HEAD, shape, top, bottom)
	_mesh.add_plain(HEAD, OrganicShape.ellipse(Vector2(0.6, -1.5), Vector2(19.8, 19.8), 0.0, 32), Color(0.62, 0.9, 1.0, 0.05), Color(0.55, 0.65, 1.0, 0.2))
	_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(-15.0, -4.0), Vector2(-13.0, -15.0), Vector2(-1.0, -18.4), 1.0, 4.2, 10), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.45))
	_mesh.add_plain(HEAD, HeroMesh.lock(Vector2(11.0, 13.0), Vector2(16.0, 9.0), Vector2(18.0, 2.0), 0.8, 2.0), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.5))
	_mesh.add(HEAD, OrganicShape.ellipse(Vector2(-11.0, -21.0), Vector2(2.4, 2.4), 0.0, 12), _hero.trim, 0.9)


func _add_turban(color: Color) -> void:
	_mesh.add(HEAD, HeroMesh.lock(Vector2(4.0, -20.0), Vector2(0.0, -34.0), Vector2(-9.0, -39.0), 3.0, 6.0, 10), WHITE)
	_mesh.add(HEAD, HeroMesh.smooth([Vector2(-19.0, -6.0), Vector2(-18.6, -18.0), Vector2(-8.0, -27.0), Vector2(5.0, -27.4), Vector2(15.6, -20.0), Vector2(17.4, -8.0), Vector2(6.0, -11.0), Vector2(-8.0, -9.6)]), color)
	var fold: Color = HeroMesh.dim(color, 0.85)
	for bend: Array in [[Vector2(-18.4, -8.0), Vector2(-6.0, -24.0), Vector2(6.0, -21.0)], [Vector2(-17.6, -14.0), Vector2(-7.0, -26.0), Vector2(5.0, -22.6)], [Vector2(17.0, -9.4), Vector2(14.0, -17.0), Vector2(6.0, -20.4)], [Vector2(15.4, -15.6), Vector2(11.0, -22.0), Vector2(6.0, -22.4)]]:
		var from: Vector2 = bend[0]
		var over: Vector2 = bend[1]
		var to: Vector2 = bend[2]
		_mesh.add_plain(HEAD, HeroMesh.lock(from, over, to, 0.8, 1.3), fold, fold)
	_mesh.add(HEAD, OrganicShape.ellipse(Vector2(5.4, -19.6), Vector2(4.4, 4.8), 0.0, 18), _hero.trim)
	_add_gem(Vector2(5.4, -19.6), Vector2(2.6, 3.0), Color("ff4f6e"))


func _add_leaf(from: Vector2, over: Vector2, to: Vector2, wide: float, color: Color) -> void:
	_mesh.add(HEAD, HeroMesh.lock(from, over, to, 1.0, wide, 12), color)
	_mesh.add_plain(HEAD, HeroMesh.lock(from, over, from.lerp(to, 0.86) + (over - from.lerp(to, 0.5)) * 0.25, 1.0, 0.3), color.lightened(0.45), color.lightened(0.45))


func _add_flower(at: Vector2, size: float, color: Color) -> void:
	var petals: Array[PackedVector2Array] = []
	for petal: int in 5:
		petals.append(OrganicShape.ellipse(at + Vector2.from_angle(TAU * petal / 5.0 - 0.3) * size * 0.72, Vector2(size * 0.72, size * 0.6), TAU * petal / 5.0 - 0.3, 12))
	_mesh.add_mass(HEAD, petals, color, 0.8)
	_mesh.add_plain(HEAD, OrganicShape.ellipse(at, Vector2.ONE * size * 0.42, 0.0, 10), Color("fff0a8"), Color("ffb53a"))


func _add_gem(at: Vector2, size: Vector2, color: Color) -> void:
	_mesh.add(HEAD, OrganicShape.ellipse(at, size, 0.0, 14), color, 0.7)
	_mesh.add_plain(HEAD, OrganicShape.ellipse(at + size * Vector2(-0.3, -0.35), size * 0.34, 0.0, 8), Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.95))


func _add_shell(at: Vector2, size: float, color: Color) -> void:
	var shape := PackedVector2Array([at + Vector2(-size * 0.25, size * 0.8), at + Vector2(size * 0.25, size * 0.8)])
	shape.append_array(HeroMesh.arc(at, Vector2(size, size * 0.95), 0.25, -PI - 0.25, 14))
	_mesh.add(HEAD, shape, color)
	for rib: float in [-0.62, -0.2, 0.2, 0.62]:
		_mesh.add_plain(HEAD, OrganicShape.tapered(at + Vector2(0.0, size * 0.7), at + Vector2(rib * size * 0.5, 0.0), at + Vector2(rib * size, -size * 0.62), 0.3, 0.6, 4), HeroMesh.dim(color, 0.7), HeroMesh.dim(color, 0.7))


func _add_bow(at: Vector2, size: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		_mesh.add(HEAD, HeroMesh.lock(at, at + Vector2(side * 5.0, 6.0) * size, at + Vector2(side * 8.0, 12.0) * size, 2.0, 3.4), HeroMesh.dim(color, 0.4))
		_mesh.add(HEAD, HeroMesh.smooth([at, at + Vector2(side * 8.0, -7.6) * size, at + Vector2(side * 13.0, -4.6) * size, at + Vector2(side * 12.0, 3.4) * size, at + Vector2(side * 7.0, 5.4) * size]), color)
		_mesh.add_plain(HEAD, HeroMesh.lock(at + Vector2(side * 2.0, 0.0), at + Vector2(side * 6.0, -1.0) * size, at + Vector2(side * 9.6, 0.4) * size, 1.8, 0.8), HeroMesh.dim(color, 0.9), HeroMesh.dim(color, 0.6))
	_mesh.add(HEAD, OrganicShape.ellipse(at, Vector2(3.0, 3.6) * size, 0.0, 14), color.lightened(0.12))


func _star(center: Vector2, size: float) -> PackedVector2Array:
	var shape := PackedVector2Array()
	for index: int in 10:
		shape.append(center + Vector2.from_angle(PI * index / 5.0 - PI * 0.5) * size * (1.0 if index % 2 == 0 else 0.48))
	return shape


func _rounded(rect: Rect2, radius: float) -> PackedVector2Array:
	var shape := PackedVector2Array()
	var corners: Array[Vector2] = [rect.end - Vector2.ONE * radius, Vector2(rect.position.x + radius, rect.end.y - radius),
			rect.position + Vector2.ONE * radius, Vector2(rect.end.x - radius, rect.position.y + radius)]
	for corner: int in 4:
		shape.append_array(HeroMesh.arc(corners[corner], Vector2.ONE * radius, PI * 0.5 * corner, PI * 0.5 * (corner + 1), 6))
	return shape
