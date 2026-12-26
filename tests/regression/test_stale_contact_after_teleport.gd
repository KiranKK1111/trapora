extends GutTest
## Bug found 2026-12-23: the physics server applies a teleport one step late, so a respawned player still
## touched whatever was at the old position. It died twice, or finished the next level instantly.
## The game no longer uses the physics server for play, but the behaviour must stay correct.

const GAMEPLAY: PackedScene = preload("res://scenes/gameplay/gameplay.tscn")
const WORLDS: Array[String] = ["res://resources/worlds/lanternwood.tres"]
const EXIT_CELL := Vector2i(12, 13)

var _session: GameplaySession
var _player: PlayerController
var _input: ScriptedInput


func before_each() -> void:
	_session = GAMEPLAY.instantiate()
	_input = ScriptedInput.new()
	add_child_autofree(_session)
	_player = _session.get_node("%Player")
	watch_signals(_session)


func _level(exit: Vector2i, spikes: Array[Rect2i]) -> LevelDefinition:
	var ground := PlatformSpec.new()
	ground.id = &"ground"
	ground.cells = Rect2i(0, 14, 32, 4)
	var level := LevelDefinition.new()
	level.spawn = Vector2i(3, 13)
	level.exit = exit
	level.platforms = [ground]
	level.spikes = spikes
	return level


func _play(levels: Array[LevelDefinition]) -> void:
	var sequence := LevelSequence.new()
	sequence.levels = levels
	_session.setup(HandcraftedLevelSource.new(sequence), _input, WorldLibrary.new(WORLDS))
	_session.start_level(1)
	_input.axis = 1.0


func _wait_for(phase: GameplaySession.Phase) -> void:
	for index: int in 400:
		if _session.phase == phase:
			return
		await get_tree().physics_frame
	fail_test("phase %d was not reached" % phase)


func test_one_death_on_spikes_counts_once() -> void:
	_play([_level(Vector2i(28, 13), [Rect2i(10, 13, 2, 1)])])
	await _wait_for(GameplaySession.Phase.DEAD)
	_input.axis = 0.0
	await _wait_for(GameplaySession.Phase.PLAYING)
	await wait_physics_frames(20)
	assert_signal_emit_count(_session, "player_died", 1)


func test_next_level_with_same_exit_is_not_finished_instantly() -> void:
	_play([_level(EXIT_CELL, []), _level(EXIT_CELL, [])])
	await _wait_for(GameplaySession.Phase.COMPLETE)
	_input.axis = 0.0
	await _wait_for(GameplaySession.Phase.PLAYING)
	await wait_physics_frames(20)
	assert_signal_emit_count(_session, "level_completed", 1)
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)


func test_next_level_with_spikes_at_the_old_exit_does_not_kill() -> void:
	_play([_level(EXIT_CELL, []), _level(Vector2i(28, 13), [Rect2i(EXIT_CELL, Vector2i(2, 1))])])
	await _wait_for(GameplaySession.Phase.COMPLETE)
	_input.axis = 0.0
	await _wait_for(GameplaySession.Phase.PLAYING)
	await wait_physics_frames(20)
	assert_signal_not_emitted(_session, "player_died")
