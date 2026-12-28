class_name LandmarkLayer
extends SceneryLayer
## Buildings and other made things in the distance. One kind gives a world a face that no other world has.

enum Kind { PYRAMIDS, PAGODAS, HOUSES, TOWERS, RUINS, CASTLES, WINDMILLS, BLOCKS, BOOKS, SHIPS, FALLS, CRYSTALS, HIVES, TENTS, PIXELS }

const FOOT: float = 900.0
## The sculpted picture of a kind, and how tall it stands compared to [member tallest]. Squares are drawn instead.
const PICTURES: Dictionary[Kind, Array] = {
	Kind.PYRAMIDS: [&"pyramid", 1.0], Kind.PAGODAS: [&"pagoda", 1.05], Kind.HOUSES: [&"houses", 1.0], Kind.TOWERS: [&"towers", 1.12], Kind.RUINS: [&"ruins", 0.9],
	Kind.CASTLES: [&"castle", 1.05], Kind.WINDMILLS: [&"windmill", 1.2], Kind.BLOCKS: [&"blocks", 1.05], Kind.BOOKS: [&"books", 1.0], Kind.SHIPS: [&"ship", 1.05],
	Kind.FALLS: [&"waterfall", 1.05], Kind.CRYSTALS: [&"crystals", 1.0], Kind.HIVES: [&"hive", 1.0], Kind.TENTS: [&"tent", 1.1],
}
## How bright lamps and windows shine, where it is not the usual.
const GLOW: Dictionary[Kind, float] = {
	Kind.PYRAMIDS: 0.0, Kind.WINDMILLS: 0.0, Kind.BLOCKS: 0.0, Kind.BOOKS: 0.0, Kind.FALLS: 0.0, Kind.CRYSTALS: 0.05, Kind.TOWERS: 0.1,
}

@export var kind: Kind
@export var tallest: float = 460.0
@export var spacing: float = 420.0
## Windows, signs and other bright details.
@export var glow: Color
## A second colour for roofs, sails, covers or water.
@export var second: Color


func _place_pictures() -> void:
	if kind == Kind.PIXELS:
		return
	var sheet: StringName = PICTURES[kind][0]
	var share: float = PICTURES[kind][1]
	var lighter: float = 0.24 if kind != Kind.CRYSTALS else 0.0
	var pictures: SpriteBatch = _add_pictures(sheet, {
		&"wood": color.lightened(lighter), &"leaf": second.lightened(lighter), &"accent": glow if kind != Kind.CRYSTALS else glow.lerp(second, 0.65), &"glow": GLOW.get(kind, 0.4) as float,
		&"shade": Color(color.darkened(0.4), 0.55),
	}, FOOT - tallest * 0.55)
	var cells: int = SpriteBatch.SHEETS[sheet].x * SpriteBatch.SHEETS[sheet].y
	var last: int = -1
	var x: float = _rng.randf_range(0.0, 60.0)
	while x < WIDTH - spacing * 0.25:
		var cell: int = _rng.randi_range(0, cells - 1)
		if cell == last:
			cell = (cell + 1) % cells
		last = cell
		pictures.add(cell, Vector2(x, FOOT + 6.0), tallest * share * _rng.randf_range(0.68, 1.0), _flip(), 0.0, _rng.randf_range(0.92, 1.06))
		x += spacing * _rng.randf_range(0.75, 1.3)


func _draw_scenery() -> void:
	if kind == Kind.PIXELS:
		var x: float = _rng.randf_range(0.0, 60.0)
		while x < WIDTH - spacing * 0.25:
			_draw_pixel_hill(x, tallest * _rng.randf_range(0.6, 1.0))
			x += spacing * _rng.randf_range(0.75, 1.3)
	_draw_base()


## A square that fades into the mist below, with coordinates relative to its foot.
func _box(x: float, left: float, right: float, top: float, bottom: float, tint: Color = color) -> void:
	var outline := PackedVector2Array([Vector2(x + left, FOOT + top), Vector2(x + right, FOOT + top), Vector2(x + right, FOOT + bottom), Vector2(x + left, FOOT + bottom)])
	_batch.add_shape(outline, OrganicShape.vertical_gradient(outline, tint, haze, FOOT + top, HAZE_FULL_Y))


func _draw_pixel_hill(x: float, tall: float) -> void:
	var cell: float = 30.0
	var columns: int = _rng.randi_range(7, 11)
	for column: int in columns:
		var rise: float = sin(PI * (column + 0.5) / columns)
		var rows: int = maxi(roundi(rise * tall / cell), 1)
		var left: float = (column - columns * 0.5) * cell
		_box(x, left, left + cell + 0.5, -rows * cell, 0.0)
		_box(x, left, left + cell + 0.5, -rows * cell, -(rows - 1) * cell, second)
		if _rng.randf() < 0.5:
			var spot: float = -_rng.randi_range(1, maxi(rows - 2, 1)) * cell
			_box(x, left, left + cell, spot, spot + cell, color.darkened(0.12))
	# A cloud and a coin made of the same squares.
	var sky: float = -tall - cell * _rng.randi_range(4, 8)
	for part: Vector3i in [Vector3i(-3, 0, 6), Vector3i(-2, 1, 4), Vector3i(-1, 2, 2)]:
		var at := Vector2(x + part.x * cell, FOOT + sky - part.y * cell)
		_batch.add([at, at + Vector2(part.z * cell, 0.0), at + Vector2(part.z * cell, -cell), at + Vector2(0.0, -cell)], Color(1.0, 1.0, 1.0, 0.85))
	var coin := Vector2(x + tall * 0.6, FOOT - tall * 0.9)
	_batch.add([coin + Vector2(-15.0, -30.0), coin + Vector2(15.0, -30.0), coin + Vector2(15.0, 30.0), coin + Vector2(-15.0, 30.0)], glow)
	_batch.add([coin + Vector2(-30.0, -15.0), coin + Vector2(30.0, -15.0), coin + Vector2(30.0, 15.0), coin + Vector2(-30.0, 15.0)], glow)
	_batch.add([coin + Vector2(-7.0, -15.0), coin + Vector2(7.0, -15.0), coin + Vector2(7.0, 15.0), coin + Vector2(-7.0, 15.0)], glow.darkened(0.25))
