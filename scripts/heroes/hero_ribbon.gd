class_name HeroRibbon
extends RefCounted
## Cloth, long hair or a tail that hangs from a bone and streams behind the hero.

const NODES: int = 10
## Where the points of a fold lie across the ribbon, and how light the cloth is there.
const ACROSS: Array[float] = [-1.0, -0.4, 0.25, 1.0]
const LIGHT: Array[float] = [-0.3, 0.02, 0.16, -0.12]

var bone: HeroRig.Bone
var at: Vector2
var length: float
## Widths at the start, the middle and the end.
var widths: Vector3
var start: Color
var end: Color
## How much the ribbon follows the wind, and the direction it hangs in at rest.
var sway: float = 1.0
var rest_angle: float = 0.0
## Extra bend from start to end, for tails that curl up.
var curl: float = 0.0
## Side to side bends, for wavy hair.
var waves: float = 0.0
## Moves the ripples, so that strands do not swing as one.
var phase: float = 0.0

## Numbers of the two strips in the mesh.
var edge: int = -1
var fill: int = -1


static func create(on: HeroRig.Bone, from: Vector2, size: float, width: Vector3, from_color: Color, to_color: Color,
		swing: float, rest: float = 0.0, curled: float = 0.0, waved: float = 0.0) -> HeroRibbon:
	var ribbon := HeroRibbon.new()
	ribbon.bone = on
	ribbon.at = from
	ribbon.length = size
	ribbon.widths = width
	ribbon.start = from_color
	ribbon.end = to_color
	ribbon.sway = swing
	ribbon.rest_angle = rest
	ribbon.curl = curled
	ribbon.waves = waved
	ribbon.phase = from.x * 0.7 + size * 0.3
	return ribbon


func add_to(mesh: HeroMesh) -> void:
	var line_leans := PackedVector2Array()
	var leans := PackedVector2Array()
	var lines := PackedColorArray()
	var colors := PackedColorArray()
	for node: int in NODES:
		var color: Color = start.lerp(end, float(node) / (NODES - 1))
		var line: Color = HeroMesh.ink(color)
		lines.append_array([line, line])
		line_leans.append_array([Vector2(0.8, 0.0), Vector2(-0.8, 0.0)])
		for across: float in ACROSS:
			leans.append(Vector2(-across * 0.7, 0.0))
		for light: float in LIGHT:
			colors.append(color.lightened(light) if light > 0.0 else HeroMesh.dim(color, -light * 2.2))
	edge = mesh.add_strip(2, lines, line_leans)
	fill = mesh.add_strip(ACROSS.size(), colors, leans)


func hang(mesh: HeroMesh, on: Transform2D, animator: HeroAnimator) -> void:
	var point: Vector2 = on * at
	# A small head has short hair: the ribbon is as large as what it hangs from.
	var size: float = on.x.length()
	var step: float = length * size / (NODES - 1)
	var wind: float = animator.cloth * sway
	var ripple: float = 0.08 + 0.2 * clampf(absf(wind), 0.0, 1.0)
	var middle: float = 2.0 * widths.y - (widths.x + widths.z) * 0.5
	# Hair and tails end in a fine point, cloth is cut.
	var is_fine: bool = widths.z < 1.0
	var edges := PackedVector2Array()
	var fills := PackedVector2Array()
	for node: int in NODES:
		var share: float = float(node) / (NODES - 1)
		var angle: float = PI * 0.5 + rest_angle + wind * (0.75 + 0.45 * share) + curl * share \
				+ ripple * sin(animator.time * 9.0 - share * 4.5 + phase) * share + waves * sin(share * 11.0 + phase)
		var direction := Vector2.from_angle(angle)
		var width: float = lerpf(lerpf(widths.x, middle, share), lerpf(middle, widths.z, share), share) * size
		var side: Vector2 = direction.orthogonal()
		var beyond: Vector2 = direction * (HeroMesh.OUTLINE_WIDTH if node == NODES - 1 else 0.0)
		var border: float = 0.15 if is_fine and node == NODES - 1 else HeroMesh.OUTLINE_WIDTH
		edges.append(point + side * (width * 0.5 + border) + beyond)
		edges.append(point - side * (width * 0.5 + border) + beyond)
		for across: float in ACROSS:
			fills.append(point - side * (width * 0.5 * across))
		point += direction * step
	mesh.bend(edge, edges)
	mesh.bend(fill, fills)
