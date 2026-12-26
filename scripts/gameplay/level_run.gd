class_name LevelRun
extends RefCounted
## A level that is being played, with everything that belongs to it. A rift puts one aside and starts another.

var definition: LevelDefinition
var world: WorldTheme
## Changes the arrangement of the scenery.
var variation: int
var runtime: LevelRuntime
var simulation: LevelSimulation
var tracker: LevelTracker
var score := ScoreKeeper.new()
## Whether the player has died in the current lap. Then some of its tricks change.
var has_died_here: bool = false
## The farthest lap so far. A lap pays only once, however often time is turned back.
var best_lap: int = 0
## Pieces that happen only once, such as treasures that were found. They do not come back after a death.
var spent: Dictionary[int, bool] = {}


func _init(p_definition: LevelDefinition, p_world: WorldTheme, p_variation: int, config: PlayerMotionConfig) -> void:
	definition = p_definition
	world = p_world
	variation = p_variation
	simulation = LevelSimulation.new(definition, config)
	tracker = LevelTracker.new(definition)
	runtime = LevelAssembler.new(world).build(definition, simulation.pieces.models)


## Puts the player at the start of the current lap, with every piece as it was in the beginning.
func place_player(power: int) -> void:
	simulation.place(tracker.get_respawn_point(), power, tracker.get_lap_range() if has_died_here else Vector2.ZERO)
	for index: int in spent:
		simulation.pieces.models[index].is_present = false


## Turns time back by one lap.
func rewind() -> void:
	tracker.lap = maxi(tracker.lap - 1, 0)
	has_died_here = false
	for index: int in definition.pieces.size():
		if definition.pieces[index].type == PieceTypes.REWINDER:
			spent[index] = true
