extends GutTest
## Plays the real gameplay scene with scripted input.

const GAMEPLAY: PackedScene = preload("res://scenes/gameplay/gameplay.tscn")
const SEQUENCE: LevelSequence = preload("res://tests/fixtures/levels/practice_sequence.tres")
const WORLDS: Array[WorldTheme] = [preload("res://resources/worlds/lanternwood.tres"), preload("res://resources/worlds/frosthollow.tres")]
const STEPS_LIMIT: int = 900
## Where the bot jumps in each practice level.
const ROUTES: Array[Array] = [
	[740.0],
	[750.0, 1270.0],
	[250.0, 580.0, 940.0, 1300.0],
]

var _session: GameplaySession
var _player: PlayerController
var _input: ScriptedInput


func before_each() -> void:
	_session = GAMEPLAY.instantiate()
	_input = ScriptedInput.new()
	add_child_autofree(_session)
	_session.setup(HandcraftedLevelSource.new(SEQUENCE), _input, WORLDS)
	_player = _session.get_node("%Player")
	watch_signals(_session)


func after_each() -> void:
	get_tree().paused = false


func _start(level: int) -> void:
	_session.start_level(level)
	await wait_physics_frames(3)


func _wait_for_phase(phase: GameplaySession.Phase) -> bool:
	for index: int in STEPS_LIMIT:
		if _session.phase == phase:
			return true
		await get_tree().physics_frame
	return false


func _bot(level: int) -> void:
	var route: Array[float] = []
	route.assign(ROUTES[level - 1])
	_input.run_right_jumping_at(_player, route)


func test_every_practice_level_can_be_finished() -> void:
	for level: int in range(1, ROUTES.size() + 1):
		await _start(level)
		_bot(level)
		assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE), "level %d" % level)
	assert_signal_not_emitted(_session, "player_died")


func test_player_stands_at_spawn() -> void:
	await _start(1)
	await wait_physics_frames(10)
	assert_true(_player.is_on_floor())
	assert_almost_eq(_player.position, Playfield.floor_point(SEQUENCE.levels[0].spawn), Vector2(0.5, 0.5))


func test_engine_jump_matches_configured_height() -> void:
	await _start(1)
	var floor_y: float = _player.position.y
	var highest: float = floor_y
	_input.press_jump()
	for index: int in 60:
		await get_tree().physics_frame
		highest = minf(highest, _player.position.y)
	assert_almost_eq(floor_y - highest, _player.config.jump_height, 2.0)
	assert_true(_player.is_on_floor(), "landed again")


func test_walls_keep_the_player_on_screen() -> void:
	await _start(1)
	_input.axis = -1.0
	await wait_physics_frames(60)
	assert_almost_eq(_player.position.x, 18.0, 0.5)


func test_spikes_kill_and_retry_starts_at_spawn() -> void:
	await _start(2)
	_input.run_right_jumping_at(_player, [750.0])
	assert_true(await _wait_for_phase(GameplaySession.Phase.DEAD))
	assert_true(_player.is_dead())
	assert_between(_player.position.x, 1290.0, 1440.0)
	_input.axis = 0.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	await wait_physics_frames(5)
	assert_false(_player.is_dead())
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING, "retry must not die again at once")
	assert_almost_eq(_player.position.x, Playfield.floor_point(SEQUENCE.levels[1].spawn).x, 0.5)
	assert_signal_emit_count(_session, "player_died", 1)


func test_falling_into_a_gap_kills() -> void:
	await _start(2)
	watch_signals(_player)
	_input.axis = 1.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.DEAD))
	assert_signal_emitted_with_parameters(_player, "died", [LevelSimulation.CAUSE_FALL])


func test_jump_retries_early() -> void:
	await _start(2)
	_player.die(&"test")
	await wait_seconds(GameplaySession.EARLY_RETRY_DELAY + 0.05)
	assert_eq(_session.phase, GameplaySession.Phase.DEAD)
	_input.press_jump()
	await wait_physics_frames(3)
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)


func test_deaths_accumulate_and_time_continues() -> void:
	await _start(2)
	for index: int in 3:
		_player.die(&"test")
		assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
		await wait_physics_frames(10)
	var stats: AttemptStats = _session.get_attempt()
	assert_eq(stats.deaths, 3)
	assert_gt(stats.time, 0.4)


func _play_long_level() -> LevelDefinition:
	var level: LevelDefinition = LevelFixtures.flat(120)
	level.checkpoints = [Vector2i(20, 13), Vector2i(60, 13)]
	level.glimmers = [Vector2i(10, 13), Vector2i(24, 13)]
	level.spikes = [Rect2i(30, 13, 2, 1)]
	var sequence := LevelSequence.new()
	sequence.levels = [level]
	_session.setup(HandcraftedLevelSource.new(sequence), _input, WORLDS)
	return level


func test_death_leads_back_to_the_last_lap_and_keeps_glimmers() -> void:
	_play_long_level()
	_session.start_level(1)
	_input.axis = 1.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.DEAD))
	assert_signal_emit_count(_session, "lap_reached", 1)
	assert_signal_emit_count(_session, "glimmer_collected", 2)
	_input.axis = 0.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_eq(_player.position, Playfield.floor_point(Vector2i(20, 13)))
	assert_eq(_session.get_attempt().collected, [0, 1] as Array[int])


func test_saved_attempt_continues_at_its_lap() -> void:
	_play_long_level()
	var saved := AttemptStats.new()
	saved.lap = 2
	saved.deaths = 5
	saved.collected = [1]
	_session.start_level(1, saved)
	await wait_physics_frames(3)
	assert_eq(_player.position, Playfield.floor_point(Vector2i(60, 13)))
	assert_eq(_session.get_attempt().deaths, 5)


func test_restart_begins_the_level_anew() -> void:
	_play_long_level()
	var saved := AttemptStats.new()
	saved.lap = 2
	_session.start_level(1, saved)
	await wait_physics_frames(3)
	_session.restart()
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_eq(_player.position, Playfield.floor_point(Vector2i(3, 13)))


func test_camera_follows_and_stops_at_the_ends() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	_session.start_level(1)
	await wait_physics_frames(2)
	var camera: PlayfieldCamera = _session.get_node("%PlayfieldCamera")
	var half: float = camera.get_viewport_rect().size.x * 0.5
	assert_eq(camera.position, Vector2(half, 540.0), "nothing left of the level is shown")
	_input.axis = 1.0
	while _player.position.x < 60 * 60.0:
		await get_tree().physics_frame
	assert_between(camera.position.x, _player.position.x, _player.position.x + 300.0, "it looks ahead")
	assert_eq(camera.position.y, 540.0)
	assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE))
	assert_almost_eq(camera.position.x, 120 * 60.0 - half, 40.0)


func test_generated_level_is_finished_by_its_proven_route() -> void:
	var generator := LevelGenerator.new(12345, _player.config)
	var route: Route = RouteFinder.new(_player.config, 1.0).find(generator.get_level(3), 20000)
	assert_true(route.is_found)
	var replay := ReplayInput.new()
	replay.start(route)
	_session.setup(generator, replay, WORLDS)
	_session.start_level(3)
	for index: int in route.steps + 5:
		if _session.phase != GameplaySession.Phase.PLAYING:
			break
		await get_tree().physics_frame
	assert_eq(_session.phase, GameplaySession.Phase.COMPLETE)
	assert_signal_not_emitted(_session, "player_died")
	assert_signal_emitted(_session, "piece_event")


func test_winning_leads_to_the_next_level_and_past_the_last_one() -> void:
	await _start(3)
	_bot(3)
	assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE))
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_eq(_session.level_number, 4)
	assert_eq(_session.get_node("%LevelHost").get_child_count(), 1, "the old level is gone")


func test_replay_starts_the_same_level_again() -> void:
	await _start(1)
	_bot(1)
	assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE))
	_session.leave_result(true)
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_eq(_session.level_number, 1)


func test_jump_skips_the_result() -> void:
	await _start(1)
	_bot(1)
	assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE))
	await wait_seconds(GameplaySession.EARLY_ADVANCE_DELAY + 0.1)
	_input.press_jump()
	await wait_physics_frames(2)
	assert_eq(_session.phase, GameplaySession.Phase.LEAVING)


func test_result_cannot_be_left_while_playing() -> void:
	await _start(1)
	_session.leave_result(false)
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)


func test_invalid_level_is_not_started() -> void:
	var broken := LevelSequence.new()
	broken.levels = [LevelDefinition.new()]
	_session.setup(HandcraftedLevelSource.new(broken), _input, WORLDS)
	_session.start_level(1)
	assert_signal_emitted(_session, "level_rejected")
	assert_signal_not_emitted(_session, "level_started")
	assert_eq(_session.phase, GameplaySession.Phase.STOPPED)


func test_pause_freezes_the_attempt() -> void:
	await _start(1)
	_input.axis = 1.0
	await wait_physics_frames(10)
	_session.set_paused(true)
	var held: Vector2 = _player.position
	for index: int in 20:
		await get_tree().physics_frame
	assert_eq(_player.position, held)
	_session.set_paused(false)
	await wait_physics_frames(10)
	assert_gt(_player.position.x, held.x)


func test_stomps_and_treats_earn_points_only_once() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	level.pieces = [PieceSpec.create(PieceTypes.FOOD, Rect2i(8, 13, 1, 1), Vector2i.ZERO, 0, 0, &"fruit")]
	_session.start_level(1)
	_input.axis = 1.0
	while _player.position.x < 12 * 60.0:
		await get_tree().physics_frame
	var worth: int = ScoreKeeper.FINDS[&"fruit"] + ScoreKeeper.GLIMMER
	assert_eq(_session.get_attempt().score, worth)
	_player.die(&"test")
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	while _player.position.x < 12 * 60.0:
		await get_tree().physics_frame
	assert_eq(_session.get_attempt().score, worth, "eating it again pays nothing")


func test_enough_glimmers_give_a_shield() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes = [Rect2i(18, 13, 1, 1)]
	level.checkpoints = [Vector2i(60, 13), Vector2i(100, 13)]
	level.glimmers.clear()
	for index: int in GameplaySession.SHIELD_PRICE:
		level.glimmers.append(Vector2i(5 + index % 9, 13))
	_session.start_level(1)
	_input.axis = 1.0
	while _player.position.x < 22 * 60.0 and _session.phase == GameplaySession.Phase.PLAYING:
		await get_tree().physics_frame
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)
	assert_signal_emit_count(_session, "shield_used", 1)


func test_title_stroll_runs_by_itself_and_earns_nothing() -> void:
	_session.start_stroll(TitleLevel.create(4), 1)
	var start: float = _player.position.x
	await wait_physics_frames(240)
	assert_gt(_player.position.x, start + 400.0)
	assert_null(_session.get_attempt(), "there is nothing to save")
	assert_signal_not_emitted(_session, "points_scored")
	assert_signal_not_emitted(_session, "piece_event")
	_session.set_paused(true)
	assert_false(get_tree().paused)
