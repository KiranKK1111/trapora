class_name LevelDefinition
extends Resource
## Everything needed to build one level. All positions are in cells.

@export var id: StringName
@export var title: String
@export var columns: int = Playfield.SCREEN_COLUMNS
## The cell the player starts in, standing on the block below it.
@export var spawn: Vector2i
## The bottom cell of the exit door, which is two cells tall.
@export var exit: Vector2i
@export var platforms: Array[PlatformSpec]
@export var spikes: Array[Rect2i]
@export var pieces: Array[PieceSpec]
## Where each lap after the first begins, from left to right.
@export var checkpoints: Array[Vector2i]
## Things to collect.
@export var glimmers: Array[Vector2i]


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
