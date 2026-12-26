extends GutTest
## Plays the real gameplay scene with scripted input.

const GAMEPLAY: PackedScene = preload("res://scenes/gameplay/gameplay.tscn")
const SEQUENCE: LevelSequence = preload("res://tests/fixtures/levels/practice_sequence.tres")
const WORLDS: Array[String] = ["res://resources/worlds/lanternwood.tres", "res://resources/worlds/frosthollow.tres"]
const RIFT_WORLDS: Array[String] = ["res://resources/worlds/rifts/hollow_below.tres", "res://resources/worlds/rifts/furnace_heart.tres"]
const STEPS_LIMIT: int = 1500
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
	_session.setup(HandcraftedLevelSource.new(SEQUENCE), _input, WorldLibrary.new(WORLDS))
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
	_session.setup(HandcraftedLevelSource.new(sequence), _input, WorldLibrary.new(WORLDS))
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
	var half: Vector2 = camera.get_viewport_rect().size * 0.5 / PlayfieldCamera.PLAY_ZOOM
	# On a very tall window more is visible than the level is high, so the level is centred.
	var height: float = maxf(Playfield.SCREEN.y - half.y, Playfield.SCREEN.y * 0.5)
	assert_almost_eq(camera.position, Vector2(half.x, height), Vector2.ONE, "nothing left of the level or below it is shown")
	_input.axis = 1.0
	while _player.position.x < 60 * 60.0:
		await get_tree().physics_frame
	assert_between(camera.position.x, _player.position.x, _player.position.x + 300.0, "it looks ahead")
	assert_almost_eq(camera.position.y, height, 1.0)
	assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE))
	assert_almost_eq(camera.position.x, 120 * 60.0 - half.x, 40.0)


func test_generated_level_is_finished_by_its_proven_route() -> void:
	var generator := LevelGenerator.new(12345, _player.config)
	var route: Route = RouteFinder.new(_player.config, 1.0).find(generator.get_level(3), 20000)
	assert_true(route.is_found)
	var replay := ReplayInput.new()
	replay.start(route)
	_session.setup(generator, replay, WorldLibrary.new(WORLDS))
	_session.food_enabled = false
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
	_session.skip_result()
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)


func test_invalid_level_is_not_started() -> void:
	var broken := LevelSequence.new()
	broken.levels = [LevelDefinition.new()]
	_session.setup(HandcraftedLevelSource.new(broken), _input, WorldLibrary.new(WORLDS))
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


func test_enough_glimmers_raise_the_power_and_a_hit_lowers_it() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes = [Rect2i(18, 13, 1, 1)]
	level.checkpoints = [Vector2i(60, 13), Vector2i(100, 13)]
	level.glimmers.clear()
	for index: int in GameplaySession.POWER_PRICE:
		level.glimmers.append(Vector2i(5 + index % 9, 13))
	_session.start_level(1)
	_input.axis = 1.0
	while _player.position.x < 22 * 60.0 and _session.phase == GameplaySession.Phase.PLAYING:
		await get_tree().physics_frame
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)
	assert_signal_emit_count(_session, "power_changed", 2)
	assert_eq(_session.get_attempt().power, 0)


func test_death_costs_one_step_of_power() -> void:
	var stats := AttemptStats.new()
	stats.power = 3
	_play_long_level()
	_session.start_level(1, stats)
	assert_eq(_player.perks.power, 3, "it was brought along")
	_player.die(&"test")
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_eq(_player.perks.power, 2)


## A level with a rift under column 14. The world behind it is short, and thorns wait in it if wanted.
func _play_rift_level(has_thorns: bool = false) -> LevelDefinition:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	level.pieces = [
		PieceSpec.create(PieceTypes.BOUNTY, Rect2i(23, 13, 2, 1)),
		PieceSpec.create(PieceTypes.VORTEX, Rect2i(26, 13, 2, 1)),
	]
	var rift: LevelDefinition = LevelFixtures.flat(40)
	rift.rift_kind = 1
	rift.glimmers = [Vector2i(6, 13)]
	level.rifts = [rift]
	if has_thorns:
		rift.spikes = [Rect2i(12, 13, 2, 1)]
	_session.setup(_session._source, _input, WorldLibrary.new(WORLDS), WorldLibrary.new(RIFT_WORLDS))
	return level


func test_rift_leads_to_another_world_and_back_to_the_same_place() -> void:
	_play_rift_level()
	_session.start_level(1)
	_input.axis = 1.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.SWALLOWED))
	var fell_at: float = _player.position.x
	assert_eq(_session.get_attempt().lap, 1)
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_true(_session.is_in_rift())
	assert_signal_emitted(_session, "rift_entered")
	assert_eq(get_signal_parameters(_session, "rift_entered")[0] as int, 1)
	assert_eq((get_signal_parameters(_session, "rift_entered")[1] as WorldTheme).id, &"furnace_heart")
	assert_eq(_player.position, Playfield.floor_point(Vector2i(3, 13)))
	assert_eq(_session.get_attempt().collected.size(), 2, "two were found before")
	assert_true(await _wait_for_phase(GameplaySession.Phase.ESCAPED))
	assert_eq(_session.get_attempt().collected.size(), 2, "glimmers from there do not count for the level")
	assert_eq(_session.get_attempt().power, 1, "an escape makes stronger")
	_input.axis = 0.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_false(_session.is_in_rift())
	assert_almost_eq(_player.position.x, fell_at, 1.0)
	assert_eq(_session.get_attempt().lap, 1)
	assert_eq(_session.get_node("%LevelHost").get_child_count(), 1)
	_input.axis = 1.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE))
	assert_signal_emit_count(_session, "rift_opened", 1, "it opens only once")


func test_death_in_a_rift_starts_the_rift_again_and_not_the_level() -> void:
	_play_rift_level(true)
	_session.start_level(1)
	_input.axis = 1.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.DEAD))
	assert_true(_session.is_in_rift())
	_input.axis = 0.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_true(_session.is_in_rift())
	assert_eq(_player.position, Playfield.floor_point(Vector2i(3, 13)))
	assert_eq(_session.get_attempt().deaths, 1)
	assert_eq(_session.get_attempt().lap, 1, "the lap of the level is kept")
	_session.start_stroll(TitleLevel.create(4), 1)
	assert_false(_session.is_in_rift(), "the title can be reached from everywhere")
	await wait_physics_frames(2)
	assert_eq(_session.get_node("%LevelHost").get_child_count(), 1)


func test_clock_turns_time_back_by_one_lap_and_only_once() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	level.pieces = [PieceSpec.create(PieceTypes.REWINDER, Rect2i(70, 13, 1, 1), Vector2i(-6, 0), 0, 0, &"", 300)]
	var saved := AttemptStats.new()
	saved.lap = 2
	_session.start_level(1, saved)
	_input.axis = 1.0
	assert_true(await _wait_for_phase(GameplaySession.Phase.REWINDING))
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_signal_emit_count(_session, "player_rewound", 1)
	assert_eq(_session.get_attempt().lap, 1)
	assert_eq(_session.get_attempt().deaths, 0, "it is not a death")
	assert_almost_eq(_player.position.x, Playfield.floor_point(Vector2i(20, 13)).x, 30.0)
	var score: int = _session.get_attempt().score
	assert_true(await _wait_for_phase(GameplaySession.Phase.COMPLETE))
	assert_signal_emit_count(_session, "player_rewound", 1)
	assert_signal_emit_count(_session, "lap_reached", 1)
	assert_signal_not_emitted(_session, "points_scored")
	assert_gt((get_signal_parameters(_session, "level_completed")[0] as AttemptStats).score, score)


func _jump_above_the_treasure() -> void:
	_input.axis = 1.0
	while _player.position.x < 6.4 * Playfield.CELL:
		await get_tree().physics_frame
	_input.axis = 0.0
	_input.press_jump()
	await wait_physics_frames(80)


func test_treasure_is_found_only_once_even_after_a_death() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	level.pieces = [PieceSpec.create(PieceTypes.BOUNTY, Rect2i(6, 13, 1, 1))]
	_session.start_level(1)
	await _jump_above_the_treasure()
	assert_eq(_session.get_attempt().score, ScoreKeeper.FINDS[BountyModel.FOUND])
	_player.die(&"test")
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	await _jump_above_the_treasure()
	assert_eq(_session.get_attempt().score, ScoreKeeper.FINDS[BountyModel.FOUND])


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


func test_diving_in_is_reported_and_seen() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	level.pieces.clear()
	level.platforms = [LevelFixtures.platform(&"west", Rect2i(0, 14, 8, 4)), LevelFixtures.platform(&"bed", Rect2i(8, 17, 12, 1)),
		LevelFixtures.platform(&"east", Rect2i(20, 14, 100, 4))]
	level.waters = [Rect2i(8, 14, 12, 4)]
	_session.setup(_session._source, _input, WorldLibrary.new(WORLDS))
	_session.start_level(1)
	var events: Array[StringName] = []
	_session.piece_event.connect(func(event: StringName, _at: Vector2) -> void: events.append(event))
	watch_signals(_session)
	_input.axis = 1.0
	var has_swum: bool = false
	for index: int in 120:
		await wait_physics_frames(1)
		has_swum = has_swum or _player.is_swimming()
	assert_true(events.has(&"splash"))
	assert_true(has_swum)
	assert_signal_emit_count(_session, "dived_in", 1)
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)


func _play_finale_level() -> LevelDefinition:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	level.checkpoints = [Vector2i(20, 13), Vector2i(105, 13)]
	level.finale = RiftBuilder.build_arena(PieceTypes.OWL, 50)
	var saved := AttemptStats.new()
	saved.lap = 2
	_session.start_level(1, saved)
	_input.axis = 1.0
	return level


func test_a_ruler_waits_behind_the_exit_and_the_mission_ends_with_its_defeat() -> void:
	_play_finale_level()
	assert_true(await _wait_for_phase(GameplaySession.Phase.CALLED))
	_input.axis = 0.0
	assert_signal_emitted(_session, "finale_called")
	assert_signal_not_emitted(_session, "level_completed")
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_true(_session.is_in_finale())
	assert_signal_emit_count(_session, "finale_entered", 1)
	_player.die(&"test")
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_true(_session.is_in_finale(), "only the fight begins again")
	assert_signal_emit_count(_session, "finale_entered", 1)
	assert_eq(_session.get_attempt().deaths, 1)
	_session._answer(0, &"rift_won")
	assert_eq(_session.phase, GameplaySession.Phase.COMPLETE)
	assert_signal_emit_count(_session, "level_completed", 1)
	assert_true(await _wait_for_phase(GameplaySession.Phase.PLAYING))
	assert_eq(_session.level_number, 2)
	assert_false(_session.is_in_rift())
	await wait_physics_frames(2)
	assert_eq(_session.get_node("%LevelHost").get_child_count(), 1, "level and arena are gone")


func test_the_phoenix_is_reported_and_followed() -> void:
	var level: LevelDefinition = _play_long_level()
	level.spikes.clear()
	level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 10, 4)), LevelFixtures.platform(&"right", Rect2i(30, 14, 90, 4))]
	level.checkpoints = [Vector2i(60, 13), Vector2i(100, 13)]
	var saved := AttemptStats.new()
	saved.power = PlayerPerks.Power.PHOENIX
	_session.power_limit = PlayerPerks.Power.PHOENIX
	_session.start_level(1, saved)
	_input.axis = 1.0
	for index: int in 400:
		if get_signal_emit_count(_session, "player_risen") > 0:
			break
		await get_tree().physics_frame
	assert_signal_emit_count(_session, "player_risen", 1)
	assert_lt(_player.position.x, 10.5 * Playfield.CELL)
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)
	assert_signal_not_emitted(_session, "player_died")


func test_night_and_storm_can_be_seen_and_go_away_again() -> void:
	var stage: WorldStage = _session.get_node("%WorldStage")
	var level: LevelDefinition = _play_long_level()
	for mood: LevelDefinition.Mood in [LevelDefinition.Mood.NIGHT, LevelDefinition.Mood.STORM, LevelDefinition.Mood.DAY]:
		level.mood = mood
		_session.start_level(1)
		await wait_physics_frames(4)
		var layers: Array[Node] = stage.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is WeatherLayer and not node.is_queued_for_deletion())
		assert_eq(layers.size(), 0 if mood == LevelDefinition.Mood.DAY else 1)
