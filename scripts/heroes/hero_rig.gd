class_name HeroRig
extends RefCounted
## A hero ready to be drawn: the looks from a definition, moved by an animator. Faces right, origin between the feet.

enum Bone {
	TORSO, HEAD, EARS, THIGH_FAR, SHIN_FAR, FOOT_FAR, THIGH_NEAR, SHIN_NEAR, FOOT_NEAR, UPPER_FAR, FORE_FAR, UPPER_NEAR, FORE_NEAR,
	EYES_OPEN, EYES_WIDE, EYES_CLOSED, EYES_HAPPY, MOUTH_SMILE, MOUTH_OPEN, TAIL, WING_FAR, WING_NEAR, TOTAL,
}

const THIGH: float = 17.0
const SHIN: float = 17.0
const UPPER_ARM: float = 11.5
const FOREARM: float = 11.0
## The clothes of the body are drawn for a shorter one, and stretched to reach from the hips to the shoulders.
const TORSO_STRETCH: float = 1.135
const SKIRT_NODES: int = 11
const HEAD_SIZE: float = 0.56
const HIDDEN := Transform2D(Vector2.ZERO, Vector2.ZERO, Vector2.ZERO)

var hero: HeroDefinition
var animator := HeroAnimator.new()

var _mesh := HeroMesh.new()
var _bones: Array[Transform2D] = []
var _ribbons: Array[HeroRibbon] = []
var _skirt_edge: int = -1
var _skirt: int = -1
var _skirt_trim: int = -1


func _init(looks: HeroDefinition) -> void:
	hero = looks
	_bones.resize(Bone.TOTAL)
	_build()
	update()


func add_ribbon(ribbon: HeroRibbon) -> void:
	ribbon.add_to(_mesh)
	_ribbons.append(ribbon)


## Call after the animator has advanced.
func update() -> void:
	var pose: HeroPose = animator.pose
	var spine: Vector2 = pose.shoulder - pose.hip
	var lean: float = spine.angle() + PI * 0.5
	_bones[Bone.TORSO] = Transform2D(lean, Vector2(1.0, TORSO_STRETCH), 0.0, pose.hip)
	_bones[Bone.HEAD] = Transform2D(pose.head_tilt + lean * 0.25, Vector2.ONE * HEAD_SIZE, 0.0, pose.head)
	_bones[Bone.EARS] = _bones[Bone.HEAD] * Transform2D(-0.45 * clampf(animator.cloth, -0.4, 1.4), Vector2(-3.0, -11.0))
	_bones[Bone.TAIL] = _bones[Bone.TORSO] * Transform2D(0.16 * sin(animator.time * 5.0) + animator.cloth * 0.25, Vector2(-6.0, -3.0))
	for side: int in 2:
		var hip: Vector2 = pose.hip + Vector2(side * 4.4 - 2.2, 0.0).rotated(lean)
		_bend(Bone.THIGH_FAR + side * 3, Bone.SHIN_FAR + side * 3, hip, pose.feet[side], THIGH, SHIN, -1.0)
		_bones[Bone.FOOT_FAR + side * 3] = Transform2D(pose.toes[side], pose.feet[side])
		var shoulder: Vector2 = pose.shoulder + Vector2(3.6 - side * 7.6, 3.0).rotated(lean)
		_bend(Bone.UPPER_FAR + side * 2, Bone.FORE_FAR + side * 2, shoulder, pose.hands[side], UPPER_ARM, FOREARM, 1.0)
		var flap: float = sin(animator.time * 13.0 + side * 0.5) * 0.35 + animator.cloth * 0.2
		_bones[Bone.WING_FAR + side] = _bones[Bone.TORSO] * Transform2D(-flap - side * 0.25, Vector2(-5.0, -14.0))
	_show_face()
	for ribbon: HeroRibbon in _ribbons:
		ribbon.hang(_mesh, _bones[ribbon.bone], animator)
	if hero.wears_skirt():
		_drape_skirt()
	_mesh.pose(_bones)


func draw_on(canvas: CanvasItem) -> void:
	_mesh.draw_on(canvas)


func get_bone(bone: Bone) -> Transform2D:
	return _bones[bone]


func get_point_count() -> int:
	return _mesh.get_point_count()


## Bends knee or elbow so that the limb ends exactly at [param to]. A limb that is too short stretches a little.
func _bend(upper: int, lower: int, from: Vector2, to: Vector2, first: float, second: float, side: float) -> void:
	var line: Vector2 = to - from
	var distance: float = maxf(line.length(), 0.1)
	var stretch: float = maxf(distance / (first + second), 1.0)
	var a: float = first * stretch
	var b: float = second * stretch
	var bent: float = acos(clampf((a * a + distance * distance - b * b) / (2.0 * a * distance), -1.0, 1.0)) * side
	var joint: Vector2 = from + line.normalized().rotated(bent) * a
	_bones[upper] = _along(from, joint, first)
	_bones[lower] = _along(joint, to, second)


func _along(from: Vector2, to: Vector2, length: float) -> Transform2D:
	var line: Vector2 = to - from
	var y: Vector2 = line / length
	return Transform2D(-line.normalized().orthogonal(), y, from) if line != Vector2.ZERO else Transform2D(0.0, from)


func _show_face() -> void:
	var head: Transform2D = _bones[Bone.HEAD]
	var is_happy: bool = animator.mood == HeroAnimator.Mood.HAPPY
	var is_startled: bool = animator.mood == HeroAnimator.Mood.STARTLED
	var is_closed: bool = (animator.is_blinking or animator.mood == HeroAnimator.Mood.HURT) and not is_happy
	_bones[Bone.EYES_HAPPY] = head if is_happy else HIDDEN
	_bones[Bone.EYES_CLOSED] = head if is_closed else HIDDEN
	_bones[Bone.EYES_WIDE] = head if is_startled and not is_closed else HIDDEN
	_bones[Bone.EYES_OPEN] = head if not is_happy and not is_closed and not is_startled else HIDDEN
	_bones[Bone.MOUTH_OPEN] = head if is_startled or is_happy else HIDDEN
	_bones[Bone.MOUTH_SMILE] = HIDDEN if is_startled or is_happy else head


## The hem follows the knees, so the legs push the cloth instead of cutting through it.
func _drape_skirt() -> void:
	var torso: Transform2D = _bones[Bone.TORSO]
	var is_long: bool = hero.wears_long_skirt()
	var is_narrow: bool = hero.outfit == HeroDefinition.Outfit.KIMONO
	var knees: Array[Vector2] = [_bones[Bone.SHIN_FAR].origin, _bones[Bone.SHIN_NEAR].origin]
	var flare: float = 7.0 if is_narrow else 11.0 if is_long else 7.6
	var drop: float = 27.0 if is_narrow else 24.0 if is_long else 11.0
	var pull: float = 1.0 if is_long else 0.75
	var left: float = minf(minf(knees[0].x, knees[1].x) * pull - flare * 0.6, animator.pose.hip.x - flare) - maxf(animator.cloth, 0.0) * 4.0
	var right: float = maxf(maxf(knees[0].x, knees[1].x) * pull + flare * 0.55, animator.pose.hip.x + flare)
	var hem_y: float = animator.pose.hip.y + drop - (right - left - 20.0) * 0.16
	var lift: float = maxf(animator.cloth, 0.0) * 4.0
	var waist: Array[Vector2] = [torso * Vector2(-5.8, -6.6), torso * Vector2(6.2, -6.6)]
	var edge := PackedVector2Array()
	var fill := PackedVector2Array()
	var trim := PackedVector2Array()
	for node: int in SKIRT_NODES:
		var share: float = float(node) / (SKIRT_NODES - 1)
		var top: Vector2 = waist[0].lerp(waist[1], share)
		var wave: float = 1.2 * sin(animator.time * 7.0 + node * 1.3) * clampf(absf(animator.cloth), 0.15, 1.0)
		# Folds hang a little lower than the cloth between them.
		var hem := Vector2(lerpf(left, right, share), hem_y + sin(share * PI) * 2.4 - lift * (1.0 - share) + wave + (0.45 if node % 2 == 0 else 0.0))
		# The cloth falls from the waist in a bell, not in a straight line.
		var middle: Vector2 = top.lerp(hem, 0.45) + Vector2((share - 0.5) * (3.4 if is_long and not is_narrow else 1.4), 0.0)
		var outward: float = (share - 0.5) * 2.0 * HeroMesh.OUTLINE_WIDTH
		for column: Vector2 in [top + Vector2(outward, -1.0), middle + Vector2(outward, 0.0), hem + Vector2(outward, HeroMesh.OUTLINE_WIDTH)]:
			edge.append(column)
		for column: Vector2 in [top, middle, hem]:
			fill.append(column)
		trim.append(middle.lerp(hem, 0.66))
		trim.append(middle.lerp(hem, 0.9))
	_mesh.bend(_skirt_edge, edge)
	_mesh.bend(_skirt, fill)
	_mesh.bend(_skirt_trim, trim)


func _add_skirt() -> void:
	var edge := PackedColorArray()
	var fill := PackedColorArray()
	var trim := PackedColorArray()
	var leans := PackedVector2Array()
	var trim_leans := PackedVector2Array()
	for node: int in SKIRT_NODES:
		var fold: float = 0.0 if node % 2 == 0 else 0.62
		var light: float = 0.5 - 0.5 * node / (SKIRT_NODES - 1)
		var side: float = 1.7 * node / (SKIRT_NODES - 1) - 0.85
		trim_leans.append_array([Vector2(side, 0.0), Vector2(side, 0.15)])
		for column: float in [0.35, 0.75, 1.0]:
			leans.append(Vector2(side * column, 0.0))
			edge.append(HeroMesh.ink(hero.top))
			fill.append(HeroMesh.dim(hero.top.lightened(0.1), clampf(fold * column + light * 0.4 + (0.3 if column < 0.5 else 0.0), 0.0, 1.0)))
		var shine: Color = HeroMesh.dim(hero.trim, fold * 0.6 + light * 0.4)
		trim.append_array([shine, shine])
	_skirt_edge = _mesh.add_strip(3, edge, leans)
	_skirt = _mesh.add_strip(3, fill, leans)
	_skirt_trim = _mesh.add_strip(2, trim, trim_leans)


## Everything from back to front.
func _build() -> void:
	var wardrobe := HeroWardrobe.new(self, _mesh)
	var head := HeroHead.new(self, _mesh)
	var hats := HeroHats.new(self, _mesh)
	wardrobe.add_behind()
	head.add_behind()
	wardrobe.add_arm(Bone.UPPER_FAR, Bone.FORE_FAR, true)
	wardrobe.add_leg(Bone.THIGH_FAR, true)
	wardrobe.add_leg(Bone.THIGH_NEAR, false)
	wardrobe.add_torso()
	if hero.wears_skirt():
		_add_skirt()
	wardrobe.add_belt()
	if hero.hat == HeroDefinition.Hat.ROBOT:
		hats.add_robot_head()
	else:
		head.add_face()
		hats.add()
	wardrobe.add_arm(Bone.UPPER_NEAR, Bone.FORE_NEAR, false)
