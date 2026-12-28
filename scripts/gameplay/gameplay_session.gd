class_name GameplaySession
extends Node2D
## Runs levels: start, die, return to the last lap, win, advance. Knows nothing about any particular level.

signal level_started(number: int, definition: LevelDefinition, stats: AttemptStats)
signal lap_reached(stats: AttemptStats)
signal glimmer_collected(stats: AttemptStats, at: Vector2)
## Something happened to a piece, such as a crumbling platform. See the piece models for the names.
signal piece_event(event: StringName, at: Vector2)
## Points were earned. [param combo] counts creatures defeated without touching the ground.
signal points_scored(stats: AttemptStats, points: int, combo: int, at: Vector2)
## The power went up by food, or down by a hit.
signal power_changed(power: PlayerPerks.Power, is_gain: bool)
## The star rush began or ended.
signal rush_changed(is_rushing: bool)
signal spark_thrown(at: Vector2)
## The player fell or walked into the water.
signal dived_in
signal thunder_struck(at: Vector2)
signal player_died(stats: AttemptStats)
signal player_retried
## Something heard and seen while the hero is being caught. Not every catch has an end: the player can start again earlier.
signal catch_event(event: StringName, at: Vector2)
signal level_completed(stats: AttemptStats)
## The ground has opened, and another world pulls the player in.
signal rift_opened
## The player has arrived there. The kind counts from 0, see [member LevelDefinition.rift_kind].
signal rift_entered(kind: int, world: WorldTheme)
signal rift_escaped(stats: AttemptStats)
## The player is back in the level.
signal rift_left
## The exit was not the end: its ruler calls the player in.
signal finale_called
signal finale_entered(arena: LevelDefinition)
## The player came back from a fall by the highest power.
signal player_risen(at: Vector2)
## Time was turned back by one lap.
signal player_rewound(stats: AttemptStats)
## The picture shows the new place and can be uncovered.
signal arrived
## The picture is about to be replaced. There are at least [constant LEAVE_TIME] seconds to cover the screen.
signal level_leaving
signal level_rejected(number: int, issues: Array[LevelIssue])
signal pause_changed(paused: bool)

enum Phase { STOPPED, STROLLING, PLAYING, DEAD, COMPLETE, LEAVING, SWALLOWED, ESCAPED, REWINDING, CALLED }

const RETRY_DELAY: float = 0.6
## A jump press retries sooner, but not so soon that the press that failed counts.
const EARLY_RETRY_DELAY: float = 0.12
## How long the result stays before the next level starts by itself.
const RESULT_TIME: float = 4.5
const EARLY_ADVANCE_DELAY: float = 0.8
const LEAVE_TIME: float = 0.3
## How long the player falls into a rift, celebrates an escape or spins back through time before the picture closes.
const SWALLOW_TIME: float = 0.9
## How strongly a rift pulls the player towards its middle.
const PULL: float = 5.0
const ESCAPE_TIME: float = 1.1
const REWIND_TIME: float = 0.7
const CALL_TIME: float = 0.7
## In front of the rift, so that the fall can be seen.
const RIFT_Z: int = 3
const WEATHERS: Dictionary[LevelDefinition.Mood, WeatherLayer.Kind] = {
	LevelDefinition.Mood.NIGHT: WeatherLayer.Kind.NIGHT, LevelDefinition.Mood.STORM: WeatherLayer.Kind.STORM,
}
## Every so many glimmers, the power rises.
const POWER_PRICE: int = 25

var phase: Phase = Phase.STOPPED
var level_number: int = 0
## A replayed route turns food off, because it was found without.
var food_enabled: bool = true
## How far food can raise the power, see [Milestones].
var power_limit: int = PlayerPerks.Power.LEGEND

var _source: LevelSource
var _input: PlayerInputSource
var _worlds: WorldLibrary
var _rift_worlds: WorldLibrary
var _validator := LevelStructureValidator.new()
var _run: LevelRun
## Shortcuts to the parts of the current run.
var _level: LevelRuntime
var _simulation: LevelSimulation
var _tracker: LevelTracker
var _score: ScoreKeeper
## The level that waits while the player is in a rift, or null.
var _outer: LevelRun
var _stats := AttemptStats.new()
var _is_picture_closing: bool = false
var _phase_time: float = 0.0
var _next_number: int = 0
var _stroll: StrollInput
var _power: PlayerPerks.Power = PlayerPerks.Power.NONE
var _was_rushing: bool = false
var _stroll_world: int = 1
## The rift that is swallowing the player.
var _vortex: VortexModel

@onready var _stage: WorldStage = %WorldStage
@onready var _level_host: Node2D = %LevelHost
@onready var _player: PlayerController = %Player
@onready var _sparks: SparkField = %SparkField
@onready var _camera: PlayfieldCamera = %PlayfieldCamera


func _ready() -> void:
	_player.died.connect(_on_player_died)


## A level that waits is not in the tree, so nobody else would free it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _outer != null and is_instance_valid(_outer.runtime):
		_outer.runtime.free()


## Call once, after the scene has entered the tree. Levels take turns through the worlds. Without worlds for the rifts,
## the ground stays closed.
func setup(source: LevelSource, input: PlayerInputSource, worlds: WorldLibrary, rift_worlds: WorldLibrary = null) -> void:
	_source = source
	_input = input
	_worlds = worlds
	_rift_worlds = rift_worlds


## Starts a level, or continues it when [param progress] from an earlier attempt is given.
func start_level(number: int, progress: AttemptStats = AttemptStats.new()) -> void:
	var definition: LevelDefinition = _source.get_level(number)
	var issues: Array[LevelIssue] = _validator.check(definition)
	if not issues.is_empty():
		_enter(Phase.STOPPED)
		level_rejected.emit(number, issues)
		return
	level_number = number
	_stats = progress
	_camera.show_close_up(false)
	_show(definition, number)
	_enter(Phase.PLAYING)
	level_started.emit(number, definition, _stats)
	_source.prepare(number + 1)
	arrived.emit()
	if not definition.rifts.is_empty() and _rift_worlds != null:
		_prepare_rift(0)


## Loads the world behind a rift in the background, and lets go of the others.
func _prepare_rift(index: int) -> void:
	var number: int = _run.definition.get_rift(index).rift_kind + 1
	_rift_worlds.keep_only(number)
	_rift_worlds.prepare(number)


## Whether the player is in a world behind a rift, or in the arena behind the exit.
func is_in_rift() -> bool:
	return _outer != null


## Whether the player faces the ruler behind the exit.
func is_in_finale() -> bool:
	return _outer != null and _run.definition == _outer.definition.finale


## Lets the player character stroll through an easy level by itself, for the title. It begins anew at the end.
func start_stroll(definition: LevelDefinition, world_number: int) -> void:
	set_paused(false)
	_stats = AttemptStats.new()
	_stroll_world = world_number
	_show(definition, world_number)
	_stroll = StrollInput.new(definition, _simulation.probe)
	_camera.show_close_up(true)
	_camera.snap_to(_player.position)
	_enter(Phase.STROLLING)


func _continue_stroll(delta: float) -> void:
	_advance(_stroll.poll(), delta)
	_tracker.update(_simulation.probe)
	for index: int in _tracker.picked:
		_level.take_glimmer(index)
	if _simulation.is_dead() or _tracker.is_finished:
		start_stroll(_run.definition, _stroll_world)


## Plays the current level again from its beginning.
func restart() -> void:
	if phase == Phase.PLAYING or phase == Phase.DEAD:
		set_paused(false)
		_leave_for(level_number)


## Leaves the result of a finished level early. The next level comes by itself, and the player keeps the power.
func skip_result() -> void:
	if phase == Phase.COMPLETE and _phase_time >= EARLY_ADVANCE_DELAY:
		_leave_for(level_number + 1)


## Only an active level can be paused.
func set_paused(paused: bool) -> void:
	if paused and (phase == Phase.STOPPED or phase == Phase.STROLLING):
		return
	if get_tree().paused != paused:
		get_tree().paused = paused
		pause_changed.emit(paused)


func get_player_position() -> Vector2:
	return _player.position


## The attempt in progress, or null when no level is being played.
func get_attempt() -> AttemptStats:
	return _stats if phase in [Phase.PLAYING, Phase.DEAD, Phase.SWALLOWED, Phase.ESCAPED, Phase.REWINDING, Phase.CALLED] else null


func get_world(number: int) -> WorldTheme:
	return _worlds.get_world(number)


func _physics_process(delta: float) -> void:
	if phase == Phase.STOPPED:
		return
	var intent: PlayerIntent = _input.poll()
	if phase == Phase.STROLLING:
		_continue_stroll(delta)
		return
	_phase_time += delta
	match phase:
		Phase.PLAYING:
			_stats.time += delta
			_advance(intent, delta)
			_apply_events()
		Phase.DEAD:
			if _show_catch(delta) or (intent.jump_pressed and _phase_time >= EARLY_RETRY_DELAY):
				_retry()
		Phase.COMPLETE:
			_advance(PlayerIntent.new(), delta)
			if _phase_time >= RESULT_TIME or intent.jump_pressed:
				skip_result()
		Phase.LEAVING:
			if _phase_time >= LEAVE_TIME and _source.is_ready(_next_number):
				start_level(_next_number, _create_next_attempt())
		Phase.SWALLOWED:
			_vortex.time += delta
			_player.position = _player.position.lerp(_vortex.rect.get_center(), 1.0 - exp(-delta * PULL))
			_level.sync(_camera.position.x, delta)
			_close_picture_after(SWALLOW_TIME, _enter_rift)
		Phase.ESCAPED:
			_level.sync(_camera.position.x, delta)
			_close_picture_after(ESCAPE_TIME, _return_from_rift)
		Phase.REWINDING:
			_level.sync(_camera.position.x, delta)
			_close_picture_after(REWIND_TIME, _rewind)
		Phase.CALLED:
			_level.sync(_camera.position.x, delta)
			_close_picture_after(CALL_TIME, _enter_finale)


## Returns whether it is over.
func _show_catch(delta: float) -> bool:
	_level.sync(_camera.position.x, delta)
	var is_over: bool = _level.advance_catch(delta)
	var prey: Prey = _player.prey
	if prey != null:
		_camera.watch(_level.get_catch_focus(), delta)
		for event: StringName in prey.events:
			catch_event.emit(event, prey.at)
		prey.events.clear()
	return is_over and _phase_time >= RETRY_DELAY


## Waits, closes the picture, and then does [param next] unseen.
func _close_picture_after(time: float, next: Callable) -> void:
	if _phase_time >= time and not _is_picture_closing:
		_is_picture_closing = true
		level_leaving.emit()
	if _phase_time >= time + LEAVE_TIME:
		next.call()
		_enter(Phase.PLAYING)
		arrived.emit()


func _create_next_attempt() -> AttemptStats:
	var next := AttemptStats.new()
	next.power = _stats.power
	return next


func _advance(intent: PlayerIntent, delta: float) -> void:
	_simulation.step(intent)
	if _simulation.has_warped:
		_player.position = _simulation.probe.feet
		_player.reset_physics_interpolation()
		if _simulation.has_risen:
			_camera.snap_to(_player.position)
			player_risen.emit(_player.position)
	_player.follow(_simulation.probe, _simulation.motor.jumped, _simulation.landing_speed, delta)
	_camera.is_chased = _simulation.pieces.hunter != null and _simulation.pieces.hunter.is_awake
	_camera.follow(_player.position, _player.velocity.x, delta)
	_player.is_on_light = _simulation.is_on_light
	if phase != Phase.STROLLING:
		_report_water()
	_sparks.show_sparks(_simulation.strikes.sparks, delta)
	_level.sync(_camera.position.x, delta)
	if phase != Phase.STROLLING:
		_report_powers()
	_score.update(_simulation.probe.on_floor and not _simulation.perks.is_rushing())
	var models: Array[PieceModel] = _simulation.pieces.models
	for index: int in models.size():
		var model: PieceModel = models[index]
		if model.event != &"":
			var at: Vector2 = model.rect.get_center()
			if phase != Phase.STROLLING:
				piece_event.emit(model.event, at)
				_add_points(_score.rate(index, model), at, _score.combo)
				_answer(index, model.event)
			model.event = &""


## Splashes and strokes sound and look like the events of pieces.
func _report_water() -> void:
	var feet: Vector2 = _simulation.probe.feet
	if _simulation.water_event != &"":
		piece_event.emit(_simulation.water_event, feet - Vector2(0.0, maxf(_simulation.motor.depth, 0.0)))
		if _simulation.probe.in_water:
			dived_in.emit()
	elif _simulation.motor.stroked and _simulation.probe.in_water:
		piece_event.emit(&"stroke", feet)


## Things pieces can do that reach beyond the level.
func _answer(index: int, event: StringName) -> void:
	match event:
		&"bounty":
			_run.spent[index] = true
		&"rift":
			if not _run.definition.rifts.is_empty() and _rift_worlds != null and phase == Phase.PLAYING:
				_run.spent[index] = true
				_vortex = _simulation.pieces.models[index]
				_player.z_index = RIFT_Z
				_enter(Phase.SWALLOWED)
				rift_opened.emit()
		&"rift_won":
			_escape()


## Puts the level aside, with everything as it is, and starts the world behind the rift.
func _enter_rift() -> void:
	_outer = _run
	_level_host.remove_child(_outer.runtime)
	var rift: LevelDefinition = _outer.definition.get_rift(_vortex.spec.phase)
	var kind: int = rift.rift_kind
	_open(LevelRun.new(rift, _rift_worlds.get_world(kind + 1), kind, _player.config))
	_place_player(_stats.power)
	rift_entered.emit(kind, _run.world)


## The arena lies in the same world as the level.
func _enter_finale() -> void:
	_outer = _run
	_level_host.remove_child(_outer.runtime)
	var arena: LevelDefinition = _outer.definition.get_finale()
	_open(LevelRun.new(arena, _outer.world, _outer.variation, _player.config))
	_place_player(_stats.power)
	finale_entered.emit(arena)


func _complete() -> void:
	_enter(Phase.COMPLETE)
	_player.celebrate()
	_stats.score += ScoreKeeper.get_bonus(_stats)
	level_completed.emit(_stats)


func _escape() -> void:
	if phase != Phase.PLAYING:
		return
	if is_in_finale():
		_complete()
		return
	_enter(Phase.ESCAPED)
	_simulation.perks.apply(PlayerPerks.POWER_FOODS[0])
	_report_powers()
	_add_points(ScoreKeeper.ESCAPE, _player.position + Vector2(0.0, -90.0), 0)
	_player.celebrate()
	rift_escaped.emit(_stats)


## Back to the very place where the ground had opened, a little stronger and safe for a moment.
func _return_from_rift() -> void:
	_run.runtime.queue_free()
	_open(_outer)
	_outer = null
	_vortex.is_present = false
	_simulation.motor.reset()
	_simulation.perks.reset(_stats.power)
	_simulation.perks.recovery_time = PlayerPerks.RECOVERY_TIME
	_show_player()
	if _vortex.spec.phase + 1 < _run.definition.rifts.size():
		_prepare_rift(_vortex.spec.phase + 1)
	rift_left.emit()


func _rewind() -> void:
	_run.rewind()
	_stats.lap = _tracker.lap
	_level.light_lanterns(_tracker.lap)
	_place_player(_simulation.perks.power)
	player_rewound.emit(_stats)


func _report_powers() -> void:
	var perks: PlayerPerks = _simulation.perks
	if perks.power != _power:
		var is_gain: bool = perks.power > _power
		_power = perks.power as PlayerPerks.Power
		_stats.power = _power
		power_changed.emit(_power, is_gain)
	if perks.is_rushing() != _was_rushing:
		_was_rushing = perks.is_rushing()
		rush_changed.emit(_was_rushing)
	if _simulation.strikes.has_thrown:
		spark_thrown.emit(_player.position)
	if _simulation.strikes.has_thundered:
		thunder_struck.emit(_player.position)
	var is_attracting: bool = _was_rushing or perks.has(PlayerPerks.Power.LEGEND)
	_tracker.pickup_reach = LevelTracker.MAGNET_REACH if is_attracting else LevelTracker.PICKUP_REACH


func _apply_events() -> void:
	if phase != Phase.PLAYING:
		return
	if _simulation.cause == LevelSimulation.CAUSE_REWIND:
		_enter(Phase.REWINDING)
		_player.tumble()
		piece_event.emit(&"rewind", _player.position)
		return
	if _simulation.is_dead():
		if _simulation.cause != LevelSimulation.CAUSE_FALL:
			_player.prey = Prey.new(_simulation.probe.feet, _simulation.probe.in_water)
			_player.prey.floor_y = _simulation.get_floor_below()
			_player.prey.find_floor = _simulation.get_floor_at
			_level.start_catch(_simulation.get_killer(), _player.prey, _run.world)
		_player.die(_simulation.cause)
		return
	_tracker.update(_simulation.probe)
	for index: int in _tracker.picked:
		_stats.score += ScoreKeeper.GLIMMER
		if is_in_rift():
			# Glimmers from another world do not count for the stars of this level.
			glimmer_collected.emit(_stats, _level.take_glimmer(index))
			continue
		_stats.collected.append(index)
		if _stats.collected.size() % POWER_PRICE == 0:
			_simulation.perks.apply(PlayerPerks.POWER_FOODS[0])
		glimmer_collected.emit(_stats, _level.take_glimmer(index))
	if _tracker.reached_lap:
		_run.has_died_here = false
		_stats.lap = _tracker.lap
		_level.light_lanterns(_tracker.lap)
		if _tracker.lap > _run.best_lap:
			_run.best_lap = _tracker.lap
			_add_points(ScoreKeeper.LAP, _player.position + Vector2(0.0, -90.0), 0)
		lap_reached.emit(_stats)
	if _tracker.is_finished and is_in_rift():
		_escape()
	elif _tracker.is_finished and _run.definition.finale != null:
		_enter(Phase.CALLED)
		_player.celebrate()
		finale_called.emit()
	elif _tracker.is_finished:
		_complete()


func _add_points(points: int, at: Vector2, combo: int) -> void:
	if points > 0:
		_stats.score += points
		points_scored.emit(_stats, points, combo, at)


## A death costs one step of power, like a hit.
func _retry() -> void:
	_place_player(maxi(_simulation.perks.power - 1, 0))
	_enter(Phase.PLAYING)
	player_retried.emit()


func _place_player(power: int) -> void:
	_run.place_player(power)
	_stats.power = power
	_show_player()


## Moves the figure, the camera and the pieces on screen to where the simulation is now.
func _show_player() -> void:
	_player.perks = _simulation.perks
	_player.is_on_light = false
	_player.joke_size = 1.0
	_player.z_index = 0
	_player.spawn_at(_simulation.probe.feet)
	_sparks.show_sparks(_simulation.strikes.sparks, 0.0)
	_power = _simulation.perks.power as PlayerPerks.Power
	_was_rushing = false
	_camera.snap_to(_player.position)
	_level.reset(_camera.position.x)


func _leave_for(number: int) -> void:
	_next_number = number
	_source.prepare(number)
	_enter(Phase.LEAVING)
	level_leaving.emit()


func _show(definition: LevelDefinition, world_number: int) -> void:
	for old: LevelRun in [_run, _outer]:
		if old != null:
			if old.runtime.is_inside_tree():
				_level_host.remove_child(old.runtime)
			old.runtime.queue_free()
	_outer = null
	_open(LevelRun.new(definition, get_world(world_number), world_number, _player.config))
	_worlds.keep_only(world_number)
	_worlds.prepare(world_number + 1)
	_simulation.food_enabled = food_enabled
	_tracker.lap = clampi(_stats.lap, 0, definition.get_lap_count() - 1)
	_run.best_lap = _tracker.lap
	_level.light_lanterns(_tracker.lap)
	for index: int in _stats.collected:
		_tracker.collected[index] = true
		_level.take_glimmer(index)
	_stats.glimmer_total = definition.glimmers.size()
	_place_player(_stats.power)


## Makes a level the one that is seen and played.
func _open(run: LevelRun) -> void:
	_run = run
	_simulation = run.simulation
	_tracker = run.tracker
	_level = run.runtime
	_score = run.score
	_simulation.perks.limit = power_limit
	var weather: WeatherLayer.Kind = WEATHERS.get(run.definition.mood, WeatherLayer.Kind.CLEAR)
	_stage.show_world(run.world, run.variation, weather)
	_level_host.modulate = WeatherLayer.GROUND_TINTS[weather]
	_level_host.add_child(run.runtime)
	_player.air = run.world.cover_highlight
	_camera.set_level_width(run.definition.columns * Playfield.CELL)


func _enter(next: Phase) -> void:
	phase = next
	_phase_time = 0.0
	_is_picture_closing = false


func _on_player_died(_cause: StringName) -> void:
	_stats.deaths += 1
	_run.has_died_here = true
	_enter(Phase.DEAD)
	player_died.emit(_stats)
