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
## A shield took a hit for the player.
signal shield_used
signal player_died(stats: AttemptStats)
signal player_retried
signal level_completed(stats: AttemptStats)
## The level is about to be replaced. There are at least [constant LEAVE_TIME] seconds to cover the screen.
signal level_leaving
signal level_rejected(number: int, issues: Array[LevelIssue])
signal pause_changed(paused: bool)

enum Phase { STOPPED, STROLLING, PLAYING, DEAD, COMPLETE, LEAVING }

const RETRY_DELAY: float = 0.6
## A jump press retries sooner, but not so soon that the press that failed counts.
const EARLY_RETRY_DELAY: float = 0.12
## How long the result stays before the next level starts by itself.
const RESULT_TIME: float = 6.0
const EARLY_ADVANCE_DELAY: float = 0.8
const LEAVE_TIME: float = 0.3
## Every so many glimmers, the player gets a shield.
const SHIELD_PRICE: int = 25

var phase: Phase = Phase.STOPPED
var level_number: int = 0

var _source: LevelSource
var _input: PlayerInputSource
var _worlds: Array[WorldTheme]
var _validator := LevelStructureValidator.new()
var _definition: LevelDefinition
var _level: LevelRuntime
var _simulation: LevelSimulation
var _tracker: LevelTracker
var _stats := AttemptStats.new()
var _score := ScoreKeeper.new()
var _phase_time: float = 0.0
var _next_number: int = 0
var _stroll: StrollInput
var _stroll_world: int = 1

@onready var _stage: WorldStage = %WorldStage
@onready var _level_host: Node2D = %LevelHost
@onready var _player: PlayerController = %Player
@onready var _camera: PlayfieldCamera = %PlayfieldCamera


func _ready() -> void:
	_player.died.connect(_on_player_died)


## Call once, after the scene has entered the tree. Levels take turns through the worlds.
func setup(source: LevelSource, input: PlayerInputSource, worlds: Array[WorldTheme]) -> void:
	_source = source
	_input = input
	_worlds = worlds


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
		start_stroll(_definition, _stroll_world)


## Plays the current level again from its beginning.
func restart() -> void:
	if phase == Phase.PLAYING or phase == Phase.DEAD:
		set_paused(false)
		_leave_for(level_number)


## Leaves a finished level for the next one, or plays it again.
func leave_result(replay: bool) -> void:
	if phase == Phase.COMPLETE:
		_leave_for(level_number if replay else level_number + 1)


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
	return _stats if phase == Phase.PLAYING or phase == Phase.DEAD else null


func get_world(number: int) -> WorldTheme:
	return _worlds[posmod(number - 1, _worlds.size())]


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
			if _phase_time >= RETRY_DELAY or (intent.jump_pressed and _phase_time >= EARLY_RETRY_DELAY):
				_retry()
		Phase.COMPLETE:
			_advance(PlayerIntent.new(), delta)
			if _phase_time >= RESULT_TIME or (intent.jump_pressed and _phase_time >= EARLY_ADVANCE_DELAY):
				leave_result(false)
		Phase.LEAVING:
			if _phase_time >= LEAVE_TIME and _source.is_ready(_next_number):
				start_level(_next_number)


func _advance(intent: PlayerIntent, delta: float) -> void:
	_simulation.step(intent)
	_player.follow(_simulation.probe, _simulation.motor.jumped, _simulation.landing_speed, delta)
	_camera.follow(_player.position, _player.velocity.x, delta)
	var perks: PlayerPerks = _simulation.perks
	_player.show_perks(perks.has_shield, perks.star_time, perks.float_time, perks.recovery_time)
	_level.sync(_camera.position.x, delta)
	if _simulation.was_hit:
		shield_used.emit()
	_score.update(_simulation.probe.on_floor and perks.star_time == 0.0)
	var models: Array[PieceModel] = _simulation.pieces.models
	for index: int in models.size():
		var model: PieceModel = models[index]
		if model.event != &"":
			var at: Vector2 = model.rect.get_center()
			if phase != Phase.STROLLING:
				piece_event.emit(model.event, at)
				_add_points(_score.rate(index, model), at, _score.combo)
			model.event = &""


func _apply_events() -> void:
	if _simulation.is_dead():
		_player.die(_simulation.cause)
		return
	_tracker.update(_simulation.probe)
	for index: int in _tracker.picked:
		_stats.collected.append(index)
		_stats.score += ScoreKeeper.GLIMMER
		if _stats.collected.size() % SHIELD_PRICE == 0:
			_simulation.perks.apply(PlayerPerks.BERRY)
		glimmer_collected.emit(_stats, _level.take_glimmer(index))
	if _tracker.reached_lap:
		_stats.lap = _tracker.lap
		_level.light_lanterns(_tracker.lap)
		_add_points(ScoreKeeper.LAP, _player.position + Vector2(0.0, -90.0), 0)
		lap_reached.emit(_stats)
	if _tracker.is_finished:
		_enter(Phase.COMPLETE)
		_player.celebrate()
		_stats.score += ScoreKeeper.get_bonus(_stats)
		level_completed.emit(_stats)


func _add_points(points: int, at: Vector2, combo: int) -> void:
	if points > 0:
		_stats.score += points
		points_scored.emit(_stats, points, combo, at)


func _retry() -> void:
	_place_player()
	_enter(Phase.PLAYING)
	player_retried.emit()


func _place_player() -> void:
	_simulation.place(_tracker.get_respawn_point())
	_player.spawn_at(_simulation.probe.feet)
	_player.show_perks(false, 0.0, 0.0, 0.0)
	_camera.snap_to(_player.position)
	_level.reset(_camera.position.x)


func _leave_for(number: int) -> void:
	_next_number = number
	_source.prepare(number)
	_enter(Phase.LEAVING)
	level_leaving.emit()


func _show(definition: LevelDefinition, world_number: int) -> void:
	if _level != null:
		_level_host.remove_child(_level)
		_level.queue_free()
	_definition = definition
	var world: WorldTheme = get_world(world_number)
	_stage.show_world(world, world_number)
	_simulation = LevelSimulation.new(definition, _player.config)
	_tracker = LevelTracker.new(definition)
	_score = ScoreKeeper.new()
	_tracker.lap = clampi(_stats.lap, 0, definition.get_lap_count() - 1)
	_level = LevelAssembler.new(world).build(definition, _simulation.pieces.models)
	_level_host.add_child(_level)
	_level.light_lanterns(_tracker.lap)
	for index: int in _stats.collected:
		_tracker.collected[index] = true
		_level.take_glimmer(index)
	_stats.glimmer_total = definition.glimmers.size()
	_camera.set_level_width(definition.columns * Playfield.CELL)
	_place_player()


func _enter(next: Phase) -> void:
	phase = next
	_phase_time = 0.0


func _on_player_died(_cause: StringName) -> void:
	_stats.deaths += 1
	_enter(Phase.DEAD)
	player_died.emit(_stats)
