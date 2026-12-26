class_name LevelDefinition
extends Resource
## Everything needed to build one level. All positions are in cells.

## How far the surface of water is below the ground around it, in pixels.
const SURFACE_DROP: float = 24.0
## What the time of day and the weather are like, or what else is wrong.
enum Mood { DAY, NIGHT, STORM, DARK, QUAKE }

@export var id: StringName
@export var title: String
## What to do here, for levels that are different from the others.
@export var command: String
@export var mood: Mood
## How many tricks nobody has seen yet begin with this level, for the first of every set of levels.
@export var new_tricks: int
@export var columns: int = Playfield.SCREEN_COLUMNS
## The cell the player starts in, standing on the block below it.
@export var spawn: Vector2i
## The bottom cell of the exit door, which is two cells tall.
@export var exit: Vector2i
@export var platforms: Array[PlatformSpec]
@export var spikes: Array[Rect2i]
## Lakes and seas. The surface is a little below the upper edge of the area, see [constant SURFACE_DROP].
@export var waters: Array[Rect2i]
@export var pieces: Array[PieceSpec]
## Where each lap after the first begins, from left to right.
@export var checkpoints: Array[Vector2i]
## Things to collect.
@export var glimmers: Array[Vector2i]
## Other worlds the player is pulled into on the way. Each is a small level of its own. The phase of a vortex tells which one
## is behind it. Each is a LevelDefinition; a class that lists itself would never be freed. See [method get_rift].
@export var rifts: Array[Resource]
## Which of the worlds behind the rifts this level belongs to, counted from 0. It only matters for a rift.
@export var rift_kind: int
## The arena behind the exit, or null. It is a LevelDefinition too.
@export var finale: Resource
## An arena has no exit. It ends when its ruler is beaten.
@export var is_arena: bool


## The area that is really wet, in pixels.
static func get_wet_area(cells: Rect2i) -> Rect2:
	return Playfield.to_pixels(cells).grow_side(SIDE_TOP, -SURFACE_DROP)


func get_finale() -> LevelDefinition:
	return finale as LevelDefinition


func get_rift(index: int) -> LevelDefinition:
	return rifts[index] as LevelDefinition


func get_exit_cells() -> Rect2i:
	return Rect2i(exit - Vector2i(0, 1), Vector2i(1, 2))


func get_lap_count() -> int:
	return checkpoints.size() + 1


## The cell a lap starts in. Laps count from 0.
func get_lap_start(lap: int) -> Vector2i:
	return spawn if lap == 0 else checkpoints[lap - 1]


## The cell that has to be reached to finish a lap.
func get_lap_goal(lap: int) -> Vector2i:
	return checkpoints[lap] if lap < checkpoints.size() else exit
