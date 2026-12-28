extends GutTest
## Starts the shipped main scene and uses it through real input events.

const SCREENS: Dictionary[String, Vector2i] = {
	"16:9 phone": Vector2i(1920, 1080),
	"20:9 phone": Vector2i(2400, 1080),
	"4:3 tablet": Vector2i(2048, 1536),
}
const SAVE_PATH: String = "user://test_main_scene.json"
const SEQUENCE: LevelSequence = preload("res://tests/fixtures/levels/practice_sequence.tres")
const MAIN: PackedScene = preload("res://scenes/bootstrap/main.tscn")

var _main: Main
var _player: PlayerController
var _session: GameplaySession
var _title: TitleScreen
var _controls: TouchControls
var _layers_visible_at_title: Array[bool]
var _layout: TouchLayout


func before_all() -> void:
	get_tree().root.size = SCREENS["16:9 phone"]
	# GUT draws its results over the corners of the screen and would take the touches.
	for layer: CanvasLayer in get_tree().root.find_children("*", "CanvasLayer", true, false):
		layer.visible = false


func before_each() -> void:
	SaveStore.new(SAVE_PATH).delete()
	_main = _create_main()
	add_child_autofree(_main)
	_player = _main.get_node("Gameplay/Player")
	_session = _main.get_node("Gameplay")
	_title = _main.get_node("TitleScreen")
	_controls = _main.get_node("Hud/TouchControls")
	var configuration := ControlConfiguration.new()
	_layout = TouchLayout.new(get_viewport().get_visible_rect(), configuration)
	await wait_physics_frames(5)
	_layers_visible_at_title = [_title.visible, (_main.get_node("Hud") as Hud).visible]
	_title.play_requested.emit()
	await wait_seconds(ScreenTransition.TIME + 0.2)


func after_each() -> void:
	get_tree().paused = false


func after_all() -> void:
	SaveStore.new(SAVE_PATH).delete()


func _create_main() -> Main:
	var main: Main = MAIN.instantiate()
	main.save_store = SaveStore.new(SAVE_PATH)
	main.level_source = HandcraftedLevelSource.new(SEQUENCE)
	return main


## Sends a touch in window coordinates, as the operating system does.
func _touch(finger: int, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = get_viewport().get_screen_transform() * point
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func test_title_leads_into_the_first_level() -> void:
	assert_eq(_layers_visible_at_title, [true, false] as Array[bool])
	assert_false(_title.visible)
	assert_eq(_session.level_number, 1)
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING)
	assert_true(_controls.is_visible_in_tree())


func test_menu_returns_to_the_title() -> void:
	_session.set_paused(true)
	(_main.get_node("%Hud") as Hud).menu_requested.emit()
	await get_tree().create_timer(ScreenTransition.TIME + 0.2).timeout
	assert_true(_title.visible)
	assert_false(get_tree().paused)
	assert_eq(_session.phase, GameplaySession.Phase.STROLLING, "Pip runs through the background")


func test_touch_moves_and_jumps() -> void:
	var start: Vector2 = _player.position
	_touch(0, _layout.right_button, true)
	await wait_physics_frames(15)
	assert_gt(_player.position.x, start.x + 50.0)
	_touch(1, _layout.jump_button, true)
	await wait_physics_frames(8)
	assert_lt(_player.position.y, start.y - 50.0)
	_touch(1, _layout.jump_button, false)
	_touch(0, _layout.right_button, false)
	await wait_physics_frames(60)
	assert_eq(_player.velocity, Vector2.ZERO)


func test_leaving_the_app_pauses_and_releases_touches() -> void:
	_touch(0, _layout.right_button, true)
	await wait_physics_frames(5)
	_main.get_node("LifecycleMonitor").notification(NOTIFICATION_APPLICATION_PAUSED)
	assert_true(get_tree().paused)
	assert_true((_main.get_node("Hud/PauseOverlay") as Control).visible)
	(_main.get_node("%Hud") as Hud).resume_requested.emit()
	assert_false(get_tree().paused)
	await wait_physics_frames(30)
	assert_eq(_player.velocity.x, 0.0, "the old touch must not keep steering")


func test_back_gesture_toggles_pause() -> void:
	var lifecycle: Node = _main.get_node("LifecycleMonitor")
	lifecycle.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_true(get_tree().paused)
	OS.delay_msec(LifecycleMonitor.BACK_REPEAT_MSEC + 20)
	lifecycle.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_false(get_tree().paused)


func test_pause_button_does_not_also_jump() -> void:
	var button: Button = _main.get_node("Hud/TopBar/Column/Row/PauseButton")
	var center: Vector2 = button.get_global_rect().get_center()
	_touch(0, center, true)
	_touch(0, center, false)
	await wait_process_frames(2)
	assert_true(get_tree().paused)
	(_main.get_node("%Hud") as Hud).resume_requested.emit()
	await wait_physics_frames(3)
	assert_true(_player.is_on_floor())


func test_progress_continues_after_closing_the_game() -> void:
	_session.lap_reached.emit(_session.get_attempt())
	_session.get_attempt().deaths = 4
	_main.get_node("LifecycleMonitor").notification(NOTIFICATION_APPLICATION_PAUSED)
	get_tree().paused = false
	var saved: SaveData = SaveStore.new(SAVE_PATH).read()
	assert_eq(saved.deaths, 4)
	saved.level = 2
	SaveStore.new(SAVE_PATH).write(saved)
	_main.free()
	_main = _create_main()
	add_child_autofree(_main)
	assert_eq((_main.get_node("TitleScreen/Content/PlayButton") as Button).text, "Continue")
	(_main.get_node("TitleScreen") as TitleScreen).play_requested.emit()
	await wait_seconds(ScreenTransition.TIME + 0.2)
	_session = _main.get_node("Gameplay")
	assert_eq(_session.level_number, 2)
	assert_eq(_session.get_attempt().deaths, 4)


func test_app_opens_on_the_title_out_of_the_dark() -> void:
	_main.free()
	_main = _create_main()
	add_child_autofree(_main)
	var cover: ColorRect = _main.get_node("%ScreenTransition/%Cover")
	assert_true(cover.visible, "Nothing half finished is shown")
	assert_false(ProjectSettings.get_setting("application/boot_splash/show_image") as bool, "No picture comes before the title")
	assert_eq((cover.material as ShaderMaterial).get_shader_parameter(&"cover_color") as Color, ProjectSettings.get_setting("application/boot_splash/bg_color") as Color)
	await wait_seconds(Main.WELCOME_TIME + 0.3)
	assert_false(cover.visible)
	assert_true((_main.get_node("TitleScreen") as TitleScreen).visible)


func test_finished_level_is_saved_as_the_next_one() -> void:
	_session.get_attempt().collected = [0, 1, 2]
	_session.level_completed.emit(_session.get_attempt())
	var saved: SaveData = SaveStore.new(SAVE_PATH).read()
	assert_eq(saved.level, 2)
	assert_eq(saved.glimmers, 3)
	assert_eq(saved.collected, [] as Array[int])


## The player never chooses a level. After a victory the next one comes, and a touch only makes it come sooner.
func test_next_level_comes_by_itself() -> void:
	var hud: Hud = _main.get_node("%Hud")
	for hurries: bool in [false, true]:
		var number: int = _session.level_number
		_session._enter(GameplaySession.Phase.COMPLETE)
		_session.level_completed.emit(_session.get_attempt() if _session.get_attempt() != null else AttemptStats.new())
		await wait_seconds(GameplaySession.EARLY_ADVANCE_DELAY + 0.3)
		var card: Control = hud.get_node("%ResultCard")
		assert_true(card.is_visible_in_tree())
		assert_eq(card.find_children("*", "BaseButton", true, false).size(), 0, "there is nothing to choose")
		if hurries:
			_touch(0, Vector2(960.0, 700.0), true)
			_touch(0, Vector2(960.0, 700.0), false)
			await wait_seconds(GameplaySession.LEAVE_TIME + 0.3)
		else:
			await wait_seconds(GameplaySession.RESULT_TIME)
		assert_eq(_session.level_number, number + 1)
		assert_eq(_session.phase, GameplaySession.Phase.PLAYING)
		assert_false(card.is_visible_in_tree())


func test_every_screen_shape_shows_the_player_and_what_is_around() -> void:
	var camera: PlayfieldCamera = _session.get_node("%PlayfieldCamera")
	for label: String in SCREENS:
		get_tree().root.size = SCREENS[label]
		await wait_process_frames(2)
		var seen: Vector2 = get_viewport().get_visible_rect().size / camera.zoom
		assert_gt(seen.x, 1500.0, "%s shows far enough ahead" % label)
		for feet: float in [840.0, 540.0, 240.0]:
			camera.snap_to(Vector2(3000.0, feet))
			var top: float = camera.position.y - seen.y * 0.5
			var bottom: float = camera.position.y + seen.y * 0.5
			assert_lt(top, feet - 180.0, "%s shows what is above a player at %d" % [label, feet])
			assert_gt(bottom, minf(feet + 420.0, Playfield.SCREEN.y - 0.5), "%s shows where a player at %d would land" % [label, feet])
	get_tree().root.size = SCREENS["16:9 phone"]


func _get_settings() -> SettingsScreen:
	return _main.get_node("%SettingsScreen")


func test_settings_apply_at_once_and_are_saved() -> void:
	_session.set_paused(true)
	(_main.get_node("%Hud") as Hud).settings_requested.emit()
	assert_true(_get_settings().visible)
	assert_false((_get_settings().get_node("%ResetButton") as Button).visible, "no starting over inside a level")
	(_get_settings().get_node("%ShakeSwitch") as BaseButton).button_pressed = false
	(_get_settings().get_node("%MusicSlider") as Slider).value = 0.0
	assert_false((_session.get_node("%PlayfieldCamera") as PlayfieldCamera).shake_enabled)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(SoundSystem.MUSIC_BUS)))
	var saved: GameSettings = SaveStore.new(SAVE_PATH).read().settings
	assert_false(saved.screen_shake)
	assert_eq(saved.music_level, 0)
	(_get_settings().get_node("%MusicSlider") as Slider).value = 8.0


func test_back_gesture_closes_the_settings_first() -> void:
	_session.set_paused(true)
	(_main.get_node("%Hud") as Hud).settings_requested.emit()
	_main.get_node("LifecycleMonitor").notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_false(_get_settings().visible)
	assert_true(get_tree().paused, "the game waits behind them")


func test_starting_over_asks_first_and_keeps_the_settings() -> void:
	_session.level_completed.emit(_session.get_attempt())
	(_main.get_node("%Hud") as Hud).menu_requested.emit()
	await get_tree().create_timer(ScreenTransition.TIME + 0.2).timeout
	_title.settings_requested.emit()
	(_get_settings().get_node("%LeftSwitch") as BaseButton).button_pressed = true
	var old_seed: int = SaveStore.new(SAVE_PATH).read().run_seed
	var reset: Button = _get_settings().get_node("%ResetButton")
	reset.pressed.emit()
	assert_eq(SaveStore.new(SAVE_PATH).read().run_seed, old_seed, "the first press only asks")
	reset.pressed.emit()
	var saved: SaveData = SaveStore.new(SAVE_PATH).read()
	assert_true(saved.is_fresh())
	assert_ne(saved.run_seed, old_seed)
	assert_eq(saved.points, 0)
	assert_true(saved.settings.left_handed)
	assert_eq((_main.get_node("TitleScreen/Content/PlayButton") as Button).text, "Play")


func test_level_from_an_older_version_starts_at_its_beginning() -> void:
	var saved := SaveData.new()
	saved.run_seed = 9
	saved.level = 3
	saved.lap = 2
	saved.collected = [1, 2]
	saved.points = 700
	saved.generator_version = LevelGenerator.VERSION - 1
	SaveStore.new(SAVE_PATH).write(saved)
	add_child_autofree(_create_main())
	var now: SaveData = SaveStore.new(SAVE_PATH).read()
	assert_eq([now.level, now.lap, now.collected.size(), now.points], [3, 0, 0, 700])


func test_slow_device_gets_plain_graphics_until_the_player_decides() -> void:
	var stage: WorldStage = _session.get_node("%WorldStage")
	assert_true(stage.is_rich)
	_main._on_speed_judged(false)
	assert_false(stage.is_rich)
	_get_settings().open(_main._save.settings, false)
	(_get_settings().get_node("%RichSwitch") as BaseButton).button_pressed = true
	_main._on_speed_judged(false)
	assert_true(stage.is_rich, "the player has the last word")
	assert_true(SaveStore.new(SAVE_PATH).read().settings.is_graphics_decided)


## The device is judged in the middle of the game, perhaps in the middle of a jump.
func test_judging_the_device_does_not_let_go_of_the_buttons() -> void:
	for is_fast: bool in [true, false]:
		_main._save.settings.is_graphics_decided = false
		_touch(0, _layout.right_button, true)
		await wait_physics_frames(3)
		_main._on_speed_judged(is_fast)
		await wait_physics_frames(3)
		assert_true((_main.get_node("%Hud") as Hud).touch_controls._tracker.is_steering(), "fast: %s" % is_fast)
		assert_gt(_player.velocity.x, 0.0, "fast: %s" % is_fast)
		_touch(0, _layout.right_button, false)
		await wait_physics_frames(3)


func test_a_chosen_hero_is_shown_and_remembered() -> void:
	assert_eq(_player.hero, _main.heroes[0])
	_title.heroes_requested.emit()
	var screen: HeroesScreen = _main.get_node("HeroesScreen")
	assert_true(screen.visible)
	var last: HeroDefinition = null
	for hero: HeroDefinition in _main.heroes:
		var button: Button = screen.get_node("%Grid").get_node(String(hero.id))
		assert_eq(button.disabled, hero.unlock_mission > 0, "%s waits for a great mission" % hero.title)
		if not button.disabled:
			last = hero
	(screen.get_node("%Grid").get_node(String(last.id)) as Button).pressed.emit()
	assert_eq(_player.hero, last)
	var again: Main = _create_main()
	add_child_autofree(again)
	assert_eq((again.get_node("Gameplay/Player") as PlayerController).hero, last)


func test_only_the_sea_is_salty() -> void:
	var main: Main = (load("res://scenes/bootstrap/main.tscn") as PackedScene).instantiate()
	for index: int in main.worlds.size():
		var theme: WorldTheme = load(main.worlds[index])
		assert_eq(theme.is_salty, main.waters[index] == LevelGenerator.Water.SEA, theme.title)
	assert_true((load(main.rift_worlds[RiftBuilder.Kind.SUNKEN]) as WorldTheme).is_salty)
	main.free()


func _finish_mission(number: int) -> SaveData:
	_session.level_number = number
	_session.level_completed.emit(AttemptStats.new())
	return SaveStore.new(SAVE_PATH).read()


func test_great_missions_are_rewarded_once_and_for_good() -> void:
	var reward: Label = _main.get_node("%Hud").get_node("%ResultReward")
	assert_eq(_finish_mission(24).record, 24)
	assert_false(reward.is_visible_in_tree())
	var saved: SaveData = _finish_mission(25)
	assert_eq(saved.record, 25)
	assert_string_contains(reward.text, "Stella")
	var points: int = saved.points
	saved = _finish_mission(50)
	assert_string_contains(reward.text, "Phoenix")
	assert_eq(_session.power_limit, PlayerPerks.Power.PHOENIX)
	points = _finish_mission(124).points
	assert_eq(_finish_mission(125).points, points + Milestones.TREASURE, "when there is no secret left, there is treasure")
	points = _finish_mission(25).points
	assert_eq(_finish_mission(125).points, points, "nothing is won twice")
	assert_eq(_finish_mission(3).record, 125)


func test_secret_heroes_open_with_the_record() -> void:
	_finish_mission(75)
	var screen: HeroesScreen = _main.get_node("HeroesScreen")
	screen.open(_player.hero, _main._save.record)
	for hero: HeroDefinition in _main.heroes:
		assert_eq((screen.get_node("%Grid").get_node(String(hero.id)) as Button).disabled, hero.unlock_mission > 75, hero.title)
	_main._save.hero = "aurelius"
	assert_eq(_main._find_hero("aurelius"), _main.heroes[0], "nobody plays a hero that is still secret")


func test_starting_over_keeps_what_was_won() -> void:
	_finish_mission(50)
	_main._start_over()
	var saved: SaveData = SaveStore.new(SAVE_PATH).read()
	assert_eq([saved.level, saved.record], [1, 50])
	assert_eq(_session.power_limit, PlayerPerks.Power.PHOENIX)
