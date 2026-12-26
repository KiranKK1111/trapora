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
	var button: Button = _main.get_node("Hud/TopBar/Row/PauseButton")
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


func test_finished_level_is_saved_as_the_next_one() -> void:
	_session.get_attempt().collected = [0, 1, 2]
	_session.level_completed.emit(_session.get_attempt())
	var saved: SaveData = SaveStore.new(SAVE_PATH).read()
	assert_eq(saved.level, 2)
	assert_eq(saved.glimmers, 3)
	assert_eq(saved.collected, [] as Array[int])


func test_every_screen_shape_shows_the_full_height() -> void:
	for label: String in SCREENS:
		get_tree().root.size = SCREENS[label]
		await wait_process_frames(2)
		var to_screen: Transform2D = get_viewport().get_canvas_transform()
		var shown: Rect2 = to_screen * Rect2(Vector2.ZERO, Playfield.SCREEN)
		assert_true(get_viewport().get_visible_rect().grow(0.5).encloses(shown), "%s shows %s" % [label, shown])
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
