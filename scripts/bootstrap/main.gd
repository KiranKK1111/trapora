class_name Main
extends Node
## Composition root: creates the services and connects the parts of the game.

## What to do in each world behind the rifts.
const FINALE_MUSIC := RiftBuilder.Kind.THRONE
const RIFT_ORDERS: Array[String] = ["Run for your life!", "Get off the floor!", "Do not look back!", "Wait until he is dizzy!", "The trees are awake!", "Follow the light!"]
## Frames that nobody sees while the first pictures are prepared, and seconds until the title is in full view.
const WELCOME_FRAMES: int = 4
const WELCOME_TIME: float = 0.75

## Levels take turns through these. They are named by their files, because having all of them loaded would fill the memory.
@export_file("*.tres") var worlds: Array[String]
## Which of them have lakes or a sea to swim in, in the same order.
@export var waters: Array[LevelGenerator.Water]
## The worlds behind the rifts, in the order of [enum RiftBuilder.Kind].
@export_file("*.tres") var rift_worlds: Array[String]
## Everyone the player can choose. The first is the default.
@export var heroes: Array[HeroDefinition]
@export var title_music: MusicTrack
@export var controls: ControlConfiguration
@export var click_sound: SoundCue
@export var trick_sound: SoundCue

## Both can be replaced before the scene enters the tree. Tests do that.
var save_store := SaveStore.new()
var level_source: LevelSource
## The first dive after the start of the app comes with a word of advice.
var _knows_swimming: bool = false

var _save: SaveData
var _library: WorldLibrary
var _rift_library: WorldLibrary
var _is_starting: bool = false
var _haptics := Haptics.new()
var _has_own_levels: bool = false
var _input: CombinedInputSource
var _frame_watch := FrameWatch.new()
var _pacer := FramePacer.new()
var _speed_meter := SpeedMeter.new()

@onready var _session: GameplaySession = %Gameplay
@onready var _hud: Hud = %Hud
@onready var _title: TitleScreen = %TitleScreen
@onready var _settings: SettingsScreen = %SettingsScreen
@onready var _heroes_screen: HeroesScreen = %HeroesScreen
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
	_library = WorldLibrary.new(worlds)
	_rift_library = WorldLibrary.new(rift_worlds)
	_session.setup(level_source, _input, _library, _rift_library)
	_hud.touch_controls.setup(pad, controls)
	_player.hero = _find_hero(_save.hero)
	_heroes_screen.setup(heroes)
	_setup_feedback()
	_connect_session()
	_connect_interface()
	_apply_settings()
	add_child(_frame_watch)
	_frame_watch.judged.connect(_on_speed_judged)
	add_child(_pacer)
	_pacer.limited.connect(func(pictures: int) -> void: _speed_meter.limit = pictures)
	add_child(_speed_meter)
	_lifecycle.interrupted.connect(_on_interrupted)
	_lifecycle.back_pressed.connect(_on_back_pressed)
	_transition.close()
	_open_title()
	_welcome()
	# The graphics chip prepares every effect when it is first seen. That happens now, not in the middle of a jump.
	(_session.get_node(^"%EffectPlayer") as EffectPlayer).warm_up(_camera.position)


## The first thing to see is the title with the walking hero. Everything stays dark, in the colour the system showed
## before, until the first pictures are ready. Then a circle opens around the hero.
func _welcome() -> void:
	Sculpture.prepare()
	for frame: int in WELCOME_FRAMES:
		await get_tree().process_frame
	if _is_starting:
		return # Somebody could not wait. The level opens the circle.
	if _title.visible:
		_title.open()
	_transition.reveal(_get_player_on_screen(), WELCOME_TIME)


func _exit_tree() -> void:
	_pacer.release()
	level_source.finish()
	_library.finish()
	_rift_library.finish()
	Sculpture.finish()
	save_store.finish()


func _load_progress() -> void:
	_save = save_store.read()
	if _save.run_seed == 0:
		_save.run_seed = maxi(randi(), 1)
	if _save.generator_version != LevelGenerator.VERSION:
		# An update changed the levels, so the saved place in the current one means nothing any more.
		_save.generator_version = LevelGenerator.VERSION
		_save.restart_level()
	_apply_record()
	save_store.write(_save)


## What was won at the great missions.
func _apply_record() -> void:
	_session.power_limit = Milestones.get_power_limit(_save.record)
	_hud.power_meter.limit = _session.power_limit


func _create_levels() -> void:
	level_source = BackgroundLevelSource.new(LevelGenerator.new(_save.run_seed, _player.config, waters))
	level_source.is_urgent = true


func _apply_settings() -> void:
	var settings: GameSettings = _save.settings
	_sounds.set_bus_volume(SoundSystem.MUSIC_BUS, float(settings.music_level) / GameSettings.HIGHEST_LEVEL)
	_sounds.set_bus_volume(SoundSystem.EFFECTS_BUS, float(settings.sound_level) / GameSettings.HIGHEST_LEVEL)
	_haptics.enabled = settings.vibration
	_camera.shake_enabled = settings.screen_shake
	_apply_graphics()
	controls.scheme = ControlConfiguration.Scheme.FLOATING_STICK if settings.use_stick else ControlConfiguration.Scheme.BUTTONS
	controls.left_handed = settings.left_handed
	controls.size_scale = lerpf(0.7, 1.45, float(settings.button_size) / GameSettings.HIGHEST_LEVEL)
	controls.opacity = lerpf(0.1, 1.0, float(settings.button_opacity) / GameSettings.HIGHEST_LEVEL)
	_hud.touch_controls.refresh_layout()
	_settings.show_controls(controls)


func _apply_graphics() -> void:
	(_session.get_node(^"%WorldStage") as WorldStage).is_rich = _save.settings.rich_graphics
	(_session.get_node(^"EffectPlayer") as EffectPlayer).is_rich = _save.settings.rich_graphics
	if _speed_meter.is_rich != _save.settings.rich_graphics and _pacer.limit != 0:
		# Other graphics, another chance to keep up with the screen. The next level finds out.
		_pacer.release()
		_speed_meter.limit = 0
	_speed_meter.is_rich = _save.settings.rich_graphics
	_speed_meter.visible = _save.settings.show_speed


func _setup_feedback() -> void:
	var feedback: GameplayFeedback = _session.get_node(^"%Feedback")
	var effects: EffectPlayer = _session.get_node(^"%EffectPlayer")
	feedback.setup(_session, _player, effects, _camera, _sounds, _haptics)
	var jokes: JokeDirector = _session.get_node(^"%JokeDirector")
	jokes.setup(_session, _player, _session.get_node(^"%PrankScreen") as PrankScreen, _session.get_node(^"%SpeechBubbles") as SpeechBubbles)
	jokes.score_shaken.connect(_hud.drop_score)
	(_session.get_node(^"%MusicDirector") as MusicDirector).setup(_session, _player, _sounds)


func _connect_session() -> void:
	_session.level_started.connect(_on_level_started)
	_session.level_leaving.connect(func() -> void: _transition.cover(_get_player_on_screen()))
	_session.arrived.connect(func() -> void: _transition.reveal(_get_player_on_screen()))
	_session.player_retried.connect(func() -> void: _transition.blink(_get_player_on_screen()))
	_session.lap_reached.connect(_on_lap_reached)
	_session.rift_entered.connect(_on_rift_entered)
	_session.finale_called.connect(func() -> void: _hud.announce("Not so fast!"))
	_session.finale_entered.connect(_on_finale_entered)
	_session.rift_escaped.connect(func(_stats: AttemptStats) -> void: _hud.announce("You escaped!"))
	_session.rift_left.connect(func() -> void:
		_sounds.play_music(_session.get_world(_session.level_number).music)
		_sounds.play_air(_session.get_world(_session.level_number).load_air()))
	_session.pause_changed.connect(_sounds.set_muffled)
	_session.player_rewound.connect(_on_player_rewound)
	_session.piece_event.connect(_on_piece_event)
	_session.dived_in.connect(_on_dived_in)
	_session.glimmer_collected.connect(func(stats: AttemptStats, _at: Vector2) -> void: _show_glimmers(stats))
	_session.points_scored.connect(_on_points_scored)
	_session.power_changed.connect(_hud.power_meter.show_power)
	_session.player_retried.connect(_on_player_retried)
	_session.player_died.connect(func(stats: AttemptStats) -> void: _hud.show_deaths(stats.deaths))
	_session.level_completed.connect(_on_level_completed)
	_session.level_rejected.connect(_on_level_rejected)
	_session.pause_changed.connect(_hud.show_paused)


func _connect_interface() -> void:
	_hud.pause_requested.connect(_session.set_paused.bind(true))
	_hud.resume_requested.connect(_session.set_paused.bind(false))
	_hud.restart_requested.connect(_session.restart)
	_hud.skip_requested.connect(_session.skip_result)
	_hud.menu_requested.connect(_return_to_title)
	_hud.settings_requested.connect(_open_settings)
	_title.settings_requested.connect(_open_settings)
	_title.heroes_requested.connect(func() -> void: _heroes_screen.open(_player.hero, _save.record))
	_heroes_screen.hero_chosen.connect(_on_hero_chosen)
	_settings.changed.connect(_on_settings_changed)
	_settings.reset_requested.connect(_start_over)
	_title.play_requested.connect(_play)
	_title.logo_letter_fell.connect(_sounds.play.bind(trick_sound))
	for button: BaseButton in find_children("*", "BaseButton", true, false):
		button.pressed.connect(_sounds.play.bind(click_sound))


func _process(_delta: float) -> void:
	_hud.power_meter.show_rush(_player.perks.star_time / PlayerPerks.STAR_TIME)


func _find_hero(id: String) -> HeroDefinition:
	for hero: HeroDefinition in heroes:
		if String(hero.id) == id and Milestones.is_unlocked(hero, _save.record):
			return hero
	return heroes[0]


func _on_hero_chosen(hero: HeroDefinition) -> void:
	_player.hero = hero
	_save.hero = String(hero.id)
	save_store.write(_save)


func _open_settings() -> void:
	_settings.open(_save.settings, _title.visible)


## Forgets all progress but keeps the settings.
func _start_over() -> void:
	var fresh := SaveData.new()
	fresh.settings = _save.settings
	fresh.hero = _save.hero
	fresh.record = _save.record
	fresh.run_seed = maxi(randi(), 1)
	fresh.generator_version = LevelGenerator.VERSION
	_save = fresh
	save_store.write(_save)
	if _has_own_levels:
		level_source.finish()
		_create_levels()
		_session.setup(level_source, _input, _library, _rift_library)
	level_source.prepare(_save.level)
	_open_title()


func _play() -> void:
	if _is_starting:
		return
	_is_starting = true
	await _transition.cover(_get_player_on_screen())
	while not level_source.is_ready(_save.level):
		await get_tree().process_frame
	# From now on the picture has to stay smooth.
	level_source.is_urgent = false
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
	_sounds.play_air(_session.get_world(_save.level).load_air())
	_sounds.set_muffled(false)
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
	stats.power = clampi(_save.power, 0, _session.power_limit)
	stats.collected = _save.collected.duplicate()
	return stats


## Saves the attempt that is being played. A finished level was already saved as the start of the next one.
func _store_attempt(is_playing: bool = false) -> void:
	var stats: AttemptStats = _session.get_attempt()
	if stats == null:
		return
	_save.level = _session.level_number
	_save.lap = stats.lap
	_save.deaths = stats.deaths
	_save.time = stats.time
	_save.score = stats.score
	_save.power = stats.power
	_save.collected = stats.collected.duplicate()
	if is_playing:
		save_store.write_soon(_save)
	else:
		save_store.write(_save)


func _show_glimmers(stats: AttemptStats) -> void:
	_hud.show_glimmers(stats.collected.size(), stats.glimmer_total)
	_hud.show_score(stats.score)


func _get_player_on_screen() -> Vector2:
	return get_viewport().get_canvas_transform() * (_session.get_player_position() + GameplayFeedback.BODY_CENTER)


func _on_level_started(number: int, definition: LevelDefinition, stats: AttemptStats) -> void:
	_hud.show_level(number, definition.title, definition.get_lap_count(), _session.get_world(number).title, definition.command)
	if definition.new_tricks > 0 and number > 1 and stats.lap == 0:
		_hud.announce("%d new tricks ahead!" % definition.new_tricks)
	_hud.show_lap(stats.lap, false)
	_hud.show_deaths(stats.deaths)
	_show_glimmers(stats)
	_hud.power_meter.show_power(stats.power, false)
	_sounds.play_music(_session.get_world(number).music)
	_sounds.play_air(_session.get_world(number).load_air(definition.mood == LevelDefinition.Mood.STORM))
	_sounds.set_muffled(false)
	_store_attempt(true)
	if not _save.settings.is_graphics_decided:
		_frame_watch.start()
	_pacer.start()


func _on_lap_reached(stats: AttemptStats) -> void:
	_hud.show_lap(stats.lap, true)
	_store_attempt(true)


func _on_player_retried() -> void:
	_hud.power_meter.show_power(_player.perks.power, false)
	_hud.announce("Try %d" % (_session.get_attempt().deaths + 1))


## The music of the other world is louder than any warning could be.
func _on_rift_entered(kind: int, world: WorldTheme) -> void:
	_hud.show_rift(world.title, RIFT_ORDERS[kind])
	_sounds.play_music(world.music)
	_sounds.play_air(world.load_air())


func _on_finale_entered(arena: LevelDefinition) -> void:
	_hud.show_rift(arena.title, arena.command)
	_sounds.play_music(_rift_library.get_world(FINALE_MUSIC + 1).music)


## Remembers a finished mission for good. Returns what was won, or nothing.
func _claim_reward(mission: int, stats: AttemptStats) -> String:
	if mission <= _save.record:
		return ""
	_save.record = mission
	_apply_record()
	if mission == Milestones.PHOENIX:
		return "New power: Phoenix!"
	for hero: HeroDefinition in heroes:
		if hero.unlock_mission == mission:
			return "New hero: %s!" % hero.title
	if Milestones.is_milestone(mission):
		stats.score += Milestones.TREASURE
		return "Treasure: %d points!" % Milestones.TREASURE
	return ""


func _on_player_rewound(stats: AttemptStats) -> void:
	_hud.show_lap(stats.lap, false)
	_hud.announce("Back to lap %d!" % (stats.lap + 1))
	_store_attempt(true)


func _on_piece_event(event: StringName, _at: Vector2) -> void:
	if event == &"bounty":
		_hud.announce("Hidden treasure!")


func _on_dived_in() -> void:
	if not _knows_swimming:
		_knows_swimming = true
		_hud.announce("Tap jump to swim up!")


func _on_level_completed(stats: AttemptStats) -> void:
	var stars: int = ScoreKeeper.get_stars(stats)
	_hud.show_reward(_claim_reward(_session.level_number, stats))
	_hud.show_result(stats.time, stats.deaths, stats.collected.size(), stats.glimmer_total, stats.score, stars, _session.level_number + 1, GameplaySession.RESULT_TIME)
	_save.level = _session.level_number + 1
	_save.glimmers += stats.collected.size()
	_save.points += stats.score
	_save.stars += stars
	_save.power = stats.power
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
	# Only the graphics: applying the controls again would let go of the buttons in the middle of a jump.
	_apply_graphics()
	save_store.write(_save)


func _on_settings_changed() -> void:
	_apply_settings()
	save_store.write(_save)


func _on_points_scored(stats: AttemptStats, points: int, combo: int, at: Vector2) -> void:
	_popups.show_points(points, combo, at)
	_hud.show_score(stats.score)


func _on_back_pressed() -> void:
	if _settings.visible:
		_settings.close()
	elif _heroes_screen.visible:
		_heroes_screen.close()
	elif _title.visible:
		get_tree().quit()
	else:
		_session.set_paused(not get_tree().paused)


func _on_level_rejected(number: int, issues: Array[LevelIssue]) -> void:
	push_error("Level %d is not playable: %s" % [number, issues])
	_transition.reveal(_get_player_on_screen())
	_hud.show_error("Level %d could not be loaded" % number)
