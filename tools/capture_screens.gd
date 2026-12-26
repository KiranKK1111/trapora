extends SceneTree
## Plays real levels with input from the route finder and saves pictures to build/screens. Needs a display.
##
## Usage: --script res://tools/capture_screens.gd -- [part of the job: title, or a level number] [seconds between pictures]

const FOLDER: String = "res://build/screens"
const SEED: int = 12345
const SCREENS: Dictionary[String, Vector2i] = {
	"phone_16x9": Vector2i(1280, 720),
	"phone_20x9": Vector2i(1600, 720),
	"tablet_4x3": Vector2i(1024, 768),
}

var _main: Main
var _session: GameplaySession
var _source: LevelGenerator


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FOLDER))
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var job: String = arguments[0] if arguments.size() > 0 else "title"
	root.size = SCREENS["phone_20x9"]
	_main = (load("res://scenes/bootstrap/main.tscn") as PackedScene).instantiate()
	_source = LevelGenerator.new(SEED, load("res://resources/player/default_motion.tres") as PlayerMotionConfig, _main.waters)
	_main.save_store = SaveStore.new("user://capture_%s.json" % job)
	_main.level_source = _source
	root.add_child(_main)
	await process_frame
	_session = _main.get_node("Gameplay")
	if job == "title":
		await _capture_shapes()
	else:
		await _play_level(int(job), float(arguments[1]) if arguments.size() > 1 else 5.0)
	_main.save_store.delete()
	quit()


func _capture_shapes() -> void:
	for label: String in SCREENS:
		root.size = SCREENS[label]
		(_main.get_node("TitleScreen") as TitleScreen).open()
		await _wait(80)
		_save(label + "_title")
	(_main.get_node("TitleScreen") as TitleScreen).close()
	for label: String in SCREENS:
		root.size = SCREENS[label]
		_session.start_level(1)
		await _wait(60)
		_save(label + "_level")
	_session.set_paused(true)
	await _wait(5)
	_save("moment_paused")


func _play_level(number: int, interval: float) -> void:
	var player: PlayerController = _session.get_node("%Player")
	var route: Route = RouteFinder.new(player.config, 1.0).find(_source.get_level(number), 40000)
	print("Level %d: route found %s, %.0f s" % [number, route.is_found, route.get_seconds()])
	var input := ReplayInput.new()
	input.start(route)
	_session.setup(_source, input, WorldLibrary.new(_main.worlds))
	_session.food_enabled = false
	(_main.get_node("TitleScreen") as TitleScreen).close()
	_session.start_level(number)
	var begin: int = Engine.get_physics_frames()
	var picture: int = 0
	while _session.phase == GameplaySession.Phase.PLAYING:
		await physics_frame
		if Engine.get_physics_frames() - begin > picture * interval * 60.0 + 30.0:
			await process_frame
			_save("level_%d_%02d" % [number, picture])
			picture += 1
	print("Level %d ended in phase %d" % [number, _session.phase])
	await _wait(45)
	_save("level_%d_result" % number)


func _wait(frames: int) -> void:
	for index: int in frames:
		await process_frame


func _save(label: String) -> void:
	root.get_texture().get_image().save_png("%s/%s.png" % [FOLDER, label])
