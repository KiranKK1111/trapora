class_name Main
extends Node
## Composition root: creates the services and connects the parts of the game.

## Levels take turns through these.
@export var worlds: Array[WorldTheme]
@export var title_music: MusicTrack
@export var controls: ControlConfiguration
@export var click_sound: SoundCue
@export var trick_sound: SoundCue

## Both can be replaced before the scene enters the tree. Tests do that.
var save_store := SaveStore.new()
var level_source: LevelSource

var _save: SaveData
var _is_starting: bool = false
var _haptics := Haptics.new()
var _has_own_levels: bool = false
var _input: CombinedInputSource
var _frame_watch := FrameWatch.new()

@onready var _session: GameplaySession = %Gameplay
@onready var _hud: Hud = %Hud
@onready var _title: TitleScreen = %TitleScreen
@onready var _settings: SettingsScreen = %SettingsScreen
@onready var _camera: PlayfieldCamera = _session.get_node(^"%PlayfieldCamera")
@onready var _popups: PointPopups = _session.get_node(^"%PointPopups")
@onready var _transition: ScreenTransition = %ScreenTransition
@onready var _lifecycle: LifecycleMonitor = %LifecycleMonitor
@onready var _sounds: SoundSystem = %SoundSystem
@onready var _player: PlayerController = _session.get_node(^"%Player")


func _ready() -> void:
	_load_progress()
	if level_source == null:
		_has_own_levels = true
		_create_levels()
	level_source.prepare(_save.level)
	# Settings change it while playing, so the resource itself stays as it is.
	controls = controls.duplicate()
	var pad := VirtualPad.new()
	var sources: Array[PlayerInputSource] = [pad, ActionInputSource.new()]
	_input = CombinedInputSource.new(sources)
	_session.setup(level_source, _input, worlds)
	_hud.touch_controls.setup(pad, controls)
	_setup_feedback()
	_connect_session()
	_connect_interface()
	_apply_settings()
	add_child(_frame_watch)
	_frame_watch.judged.connect(_on_speed_judged)
	_lifecycle.interrupted.connect(_on_interrupted)
	_lifecycle.back_pressed.connect(_on_back_pressed)
	_open_title()


func _exit_tree() -> void:
	level_source.finish()


func _load_progress() -> void:
	_save = save_store.read()
	if _save.run_seed == 0:
		_save.run_seed = maxi(randi(), 1)
	if _save.generator_version != LevelGenerator.VERSION:
		# An update changed the levels, so the saved place in the current one means nothing any more.
		_save.generator_version = LevelGenerator.VERSION
		_save.restart_level()
	save_store.write(_save)


func _create_levels() -> void:
	level_source = BackgroundLevelSource.new(LevelGenerator.new(_save.run_seed, _player.config))


func _apply_settings() -> void:
	var settings: GameSettings = _save.settings
	_sounds.set_bus_volume(SoundSystem.MUSIC_BUS, float(settings.music_level) / GameSettings.HIGHEST_LEVEL)
	_sounds.set_bus_volume(SoundSystem.EFFECTS_BUS, float(settings.sound_level) / GameSettings.HIGHEST_LEVEL)
	_haptics.enabled = settings.vibration
	_camera.shake_enabled = settings.screen_shake
	(_session.get_node(^"%WorldStage") as WorldStage).is_rich = settings.rich_graphics
	controls.scheme = ControlConfiguration.Scheme.FLOATING_STICK if settings.use_stick else ControlConfiguration.Scheme.BUTTONS
	controls.left_handed = settings.left_handed
	controls.size_scale = lerpf(0.7, 1.45, float(settings.button_size) / GameSettings.HIGHEST_LEVEL)
	controls.opacity = lerpf(0.1, 1.0, float(settings.button_opacity) / GameSettings.HIGHEST_LEVEL)
	_hud.touch_controls.refresh_layout()
	_settings.show_controls(controls)


func _setup_feedback() -> void:
	var feedback: GameplayFeedback = _session.get_node(^"%Feedback")
	var effects: EffectPlayer = _session.get_node(^"%EffectPlayer")
	feedback.setup(_session, _player, effects, _camera, _sounds, _haptics)
	(_session.get_node(^"%MusicDirector") as MusicDirector).setup(_session, _player, _sounds)


func _connect_session() -> void:
	_session.level_started.connect(_on_level_started)
	_session.level_leaving.connect(func() -> void: _transition.cover(_get_player_on_screen()))
	_session.lap_reached.connect(_on_lap_reached)
	_session.glimmer_collected.connect(func(stats: AttemptStats, _at: Vector2) -> void: _show_glimmers(stats))
	_session.points_scored.connect(_on_points_scored)
	_session.player_died.connect(func(stats: AttemptStats) -> void: _hud.show_deaths(stats.deaths))
	_session.level_completed.connect(_on_level_completed)
	_session.level_rejected.connect(_on_level_rejected)
	_session.pause_changed.connect(_hud.show_paused)


func _connect_interface() -> void:
	_hud.pause_requested.connect(_session.set_paused.bind(true))
	_hud.resume_requested.connect(_session.set_paused.bind(false))
	_hud.restart_requested.connect(_session.restart)
	_hud.next_requested.connect(_session.leave_result.bind(false))
	_hud.replay_requested.connect(_session.leave_result.bind(true))
	_hud.menu_requested.connect(_return_to_title)
	_hud.settings_requested.connect(_open_settings)
	_title.settings_requested.connect(_open_settings)
	_settings.changed.connect(_on_settings_changed)
	_settings.reset_requested.connect(_start_over)
	_title.play_requested.connect(_play)
	_title.logo_letter_fell.connect(_sounds.play.bind(trick_sound))
	for button: BaseButton in find_children("*", "BaseButton", true, false):
		button.pressed.connect(_sounds.play.bind(click_sound))


func _open_settings() -> void:
	_settings.open(_save.settings, _title.visible)


## Forgets all progress but keeps the settings.
func _start_over() -> void:
	var fresh := SaveData.new()
	fresh.settings = _save.settings
	fresh.run_seed = maxi(randi(), 1)
	fresh.generator_version = LevelGenerator.VERSION
	_save = fresh
	save_store.write(_save)
	if _has_own_levels:
		level_source.finish()
		_create_levels()
		_session.setup(level_source, _input, worlds)
	level_source.prepare(_save.level)
	_open_title()


func _play() -> void:
	if _is_starting:
		return
	_is_starting = true
	await _transition.cover(_get_player_on_screen())
	while not level_source.is_ready(_save.level):
		await get_tree().process_frame
	_title.close()
	_is_starting = false
	_session.start_level(_save.level, _create_stats())


func _return_to_title() -> void:
	_store_attempt()
	await _transition.cover(_get_player_on_screen())
	_open_title()
	_transition.reveal(_get_player_on_screen())


func _open_title() -> void:
	_session.start_stroll(TitleLevel.create(_save.run_seed), _save.level)
	_sounds.play_music(title_music)
	_hud.hide()
	_title.open()
	if _save.is_fresh():
		_title.hide_progress()
	else:
		_title.show_progress(_save.level, _save.lap, _save.points + _save.score, _save.stars)


## The saved attempt, ready to be continued.
func _create_stats() -> AttemptStats:
	var stats := AttemptStats.new()
	stats.lap = _save.lap
	stats.deaths = _save.deaths
	stats.time = _save.time
	stats.score = _save.score
	stats.collected = _save.collected.duplicate()
	return stats


## Saves the attempt that is being played. A finished level was already saved as the start of the next one.
func _store_attempt() -> void:
	var stats: AttemptStats = _session.get_attempt()
	if stats == null:
		return
	_save.level = _session.level_number
	_save.lap = stats.lap
	_save.deaths = stats.deaths
	_save.time = stats.time
	_save.score = stats.score
	_save.collected = stats.collected.duplicate()
	save_store.write(_save)


func _show_glimmers(stats: AttemptStats) -> void:
	_hud.show_glimmers(stats.collected.size(), stats.glimmer_total)
	_hud.show_score(stats.score)


func _get_player_on_screen() -> Vector2:
	return get_viewport().get_canvas_transform() * (_session.get_player_position() + GameplayFeedback.BODY_CENTER)


func _on_level_started(number: int, definition: LevelDefinition, stats: AttemptStats) -> void:
	_hud.show_level(number, definition.title, definition.get_lap_count(), _session.get_world(number).title)
	_hud.show_lap(stats.lap, false)
	_hud.show_deaths(stats.deaths)
	_show_glimmers(stats)
	_sounds.play_music(_session.get_world(number).music)
	_transition.reveal(_get_player_on_screen())
	_store_attempt()
	if not _save.settings.is_graphics_decided:
		_frame_watch.start()


func _on_lap_reached(stats: AttemptStats) -> void:
	_hud.show_lap(stats.lap, true)
	_store_attempt()


func _on_level_completed(stats: AttemptStats) -> void:
	var stars: int = ScoreKeeper.get_stars(stats)
	_hud.show_result(stats.time, stats.deaths, stats.collected.size(), stats.glimmer_total, stats.score, stars)
	_save.level = _session.level_number + 1
	_save.glimmers += stats.collected.size()
	_save.points += stats.score
	_save.stars += stars
	_save.restart_level()
	save_store.write(_save)


func _on_interrupted() -> void:
	_store_attempt()
	_session.set_paused(true)


## A device that cannot keep up gets the plain graphics. The player can turn the effects back on in the settings.
func _on_speed_judged(is_fast: bool) -> void:
	if _save.settings.is_graphics_decided:
		return
	_save.settings.is_graphics_decided = true
	_save.settings.rich_graphics = _save.settings.rich_graphics and is_fast
	_on_settings_changed()


func _on_settings_changed() -> void:
	_apply_settings()
	save_store.write(_save)


func _on_points_scored(stats: AttemptStats, points: int, combo: int, at: Vector2) -> void:
	_popups.show_points(points, combo, at)
	_hud.show_score(stats.score)


func _on_back_pressed() -> void:
	if _settings.visible:
		_settings.close()
	elif _title.visible:
		get_tree().quit()
	else:
		_session.set_paused(not get_tree().paused)


func _on_level_rejected(number: int, issues: Array[LevelIssue]) -> void:
	push_error("Level %d is not playable: %s" % [number, issues])
	_transition.reveal(_get_player_on_screen())
	_hud.show_error("Level %d could not be loaded" % number)
