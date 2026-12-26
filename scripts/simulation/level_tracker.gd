class_name LevelTracker
extends RefCounted
## Notices what the player reaches in a level: laps, glimmers and the exit.

const PICKUP_REACH: float = 30.0
const MAGNET_REACH: float = 170.0
const DOOR_HALF_WIDTH: float = 10.0
const DOOR_HEIGHT: float = 60.0

## The lap the player is in, counted from 0.
var lap: int = 0
var collected: Dictionary[int, bool] = {}
## What happened in the last update.
var reached_lap: bool = false
var picked: Array[int] = []
var is_finished: bool = false
## Glimmers within this distance come to the player.
var pickup_reach: float = PICKUP_REACH

var _level: LevelDefinition
var _glimmers_by_column: Dictionary[int, Array] = {}


func _init(level: LevelDefinition) -> void:
	_level = level
	for index: int in level.glimmers.size():
		var column: int = level.glimmers[index].x
		if not _glimmers_by_column.has(column):
			var fresh: Array[int] = []
			_glimmers_by_column[column] = fresh
		_glimmers_by_column[column].append(index)


func update(player: PlayerProbe) -> void:
	_update_lap(player)
	_update_glimmers(player.get_rect())
	var door: Vector2 = Playfield.floor_point(_level.exit)
	var is_inside: bool = player.get_rect().intersects(
			Rect2(door.x - DOOR_HALF_WIDTH, door.y - DOOR_HEIGHT, DOOR_HALF_WIDTH * 2.0, DOOR_HEIGHT))
	# Someone who jumps over the door has arrived too.
	is_finished = not _level.is_arena and (is_inside or (player.on_floor and player.feet.x > door.x))


func get_respawn_point() -> Vector2:
	return Playfield.floor_point(_level.get_lap_start(lap))


## The x positions where the current lap begins and ends.
func get_lap_range() -> Vector2:
	var from: float = Playfield.floor_point(_level.get_lap_start(lap)).x - Playfield.CELL * 3.0
	var is_last: bool = lap + 1 >= _level.get_lap_count()
	return Vector2(from, INF if is_last else Playfield.floor_point(_level.get_lap_start(lap + 1)).x - Playfield.CELL * 3.0)


func _update_lap(player: PlayerProbe) -> void:
	reached_lap = false
	while lap + 1 < _level.get_lap_count() and player.feet.x >= Playfield.floor_point(_level.get_lap_start(lap + 1)).x:
		lap += 1
		reached_lap = true


func _update_glimmers(area: Rect2) -> void:
	picked.clear()
	var middle: int = floori(area.get_center().x / Playfield.CELL)
	var columns: int = ceili((pickup_reach + PlayerProbe.SIZE.x) / Playfield.CELL)
	for column: int in range(middle - columns, middle + columns + 1):
		if not _glimmers_by_column.has(column):
			continue
		for index: int in _glimmers_by_column[column]:
			if not collected.has(index) and area.grow(pickup_reach).has_point(get_center(_level.glimmers[index])):
				collected[index] = true
				picked.append(index)


static func get_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * Playfield.CELL
