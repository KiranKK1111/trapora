extends GutTest

var _level: LevelDefinition
var _tracker: LevelTracker
var _player := PlayerProbe.new()


func before_each() -> void:
	_level = LevelFixtures.flat(100)
	_level.checkpoints = [Vector2i(30, 13), Vector2i(60, 13)]
	_level.glimmers = [Vector2i(10, 13), Vector2i(10, 8)]
	_tracker = LevelTracker.new(_level)


func _visit(column: int, height: float = 0.0) -> void:
	_player.feet = Playfield.floor_point(Vector2i(column, 13)) - Vector2(0.0, height)
	_player.on_floor = height == 0.0
	_tracker.update(_player)


func test_laps_are_reached_even_when_jumping_over_the_lantern() -> void:
	_visit(29)
	assert_eq(_tracker.lap, 0)
	_visit(31, 150.0)
	assert_true(_tracker.reached_lap)
	assert_eq(_tracker.lap, 1)
	assert_eq(_tracker.get_respawn_point(), Playfield.floor_point(Vector2i(30, 13)))


func test_walking_back_keeps_the_lap() -> void:
	_visit(31)
	_visit(20)
	assert_eq(_tracker.lap, 1)
	assert_false(_tracker.reached_lap)


func test_glimmers_are_collected_once() -> void:
	_visit(10)
	assert_eq(_tracker.picked, [0] as Array[int])
	_visit(10)
	assert_eq(_tracker.picked, [] as Array[int])


func test_exit_finishes_the_level() -> void:
	_visit(95)
	assert_false(_tracker.is_finished)
	_visit(96)
	assert_true(_tracker.is_finished)


func test_jumping_over_the_exit_finishes_after_landing() -> void:
	_visit(98, 120.0)
	assert_false(_tracker.is_finished)
	_visit(98)
	assert_true(_tracker.is_finished)
