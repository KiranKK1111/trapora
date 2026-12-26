class_name GrowthLayer
extends SceneryLayer
## Large plants with a shape of their own, on land and under water.

enum Kind { CORAL, KELP, PALMS, WILLOWS, ACACIAS, BAMBOO, BLOSSOMS, CACTI, DEADWOOD }

const FOOT: float = 900.0
const SHEETS: Dictionary[Kind, StringName] = {
	Kind.CORAL: &"corals", Kind.KELP: &"corals", Kind.PALMS: &"palms", Kind.WILLOWS: &"willows", Kind.ACACIAS: &"acacias",
	Kind.BAMBOO: &"bamboo", Kind.BLOSSOMS: &"blossoms", Kind.CACTI: &"cacti", Kind.DEADWOOD: &"deadwood",
}
## Which cells of the sheet a kind may use. All of them if it is not listed.
const CELLS: Dictionary[Kind, Array] = {Kind.CORAL: [0, 1, 2, 3, 4, 5, 7], Kind.KELP: [6]}

@export var kind: Kind
@export var tallest: float = 460.0
@export var spacing: float = 320.0
## Leaves or blossoms.
@export var leaf: Color


func _place_pictures() -> void:
	var sheet: StringName = SHEETS[kind]
	var is_wet: bool = kind == Kind.CORAL or kind == Kind.KELP
	var paint: Dictionary[StringName, Variant] = {&"wood": color, &"leaf": leaf, &"accent": leaf.lightened(0.45), &"is_natural": is_wet}
	if is_wet:
		paint[&"haze_everywhere"] = 0.35
	if kind == Kind.CACTI:
		# The flowers are bright, the skin has the colour of the leaf.
		paint = {&"wood": color.lerp(Color("fff4d8"), 0.6), &"leaf": color, &"accent": leaf}
	if kind == Kind.BAMBOO:
		paint[&"wood"] = color.lerp(leaf, 0.35)
	var batch: SpriteBatch = _add_pictures(sheet, paint, FOOT - tallest * 0.5)
	var grid: Vector2i = SpriteBatch.SHEETS[sheet]
	var cells: Array = CELLS.get(kind, range(grid.x * grid.y))
	# The pictures are higher than the plants in them, and bamboo leaves the screen above.
	var scale_up: float = 2.3 if kind == Kind.BAMBOO else 1.2
	var x: float = _rng.randf_range(0.0, 60.0)
	while x < WIDTH - spacing * 0.25:
		var tall: float = tallest * _rng.randf_range(0.72, 1.08) * scale_up
		var cell: int = cells[_rng.randi_range(0, cells.size() - 1)]
		var sway: float = 0.0 if kind in [Kind.CACTI, Kind.DEADWOOD, Kind.CORAL] else 0.22
		batch.add(cell, Vector2(x, FOOT), tall, _flip(), sway, _rng.randf_range(0.9, 1.06))
		x += spacing * _rng.randf_range(0.7, 1.35)


func _draw_scenery() -> void:
	_draw_base()
