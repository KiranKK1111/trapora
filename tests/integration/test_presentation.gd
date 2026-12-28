extends GutTest
## Sound, effects and scenery: complete, connected, and without influence on play.

const WORLD: WorldTheme = preload("res://resources/worlds/lanternwood.tres")
const WORLDS: String = "res://resources/worlds"
const CUES: String = "res://resources/audio"
const EFFECTS: String = "res://resources/effects"


func test_every_sound_cue_has_playable_variations() -> void:
	var checked: int = 0
	for file: String in DirAccess.get_files_at(CUES):
		var cue: SoundCue = load(CUES.path_join(file))
		assert_gt(cue.variations.size(), 0, file)
		for stream: AudioStream in cue.variations:
			# Long enough for the echo of a hall to die away, short enough that a new try does not start under the old one.
			assert_between(stream.get_length(), 0.04, 3.1, file)
		checked += 1
	assert_gt(checked, 5)


func test_sound_system_does_not_repeat_a_variation() -> void:
	var sounds := SoundSystem.new()
	add_child_autofree(sounds)
	var cue: SoundCue = load(CUES.path_join("step.tres"))
	var last: AudioStream = null
	for index: int in 20:
		sounds.play(cue)
		var voice: AudioStreamPlayer = sounds.get_child(index % SoundSystem.VOICES)
		assert_ne(voice.stream, last)
		last = voice.stream


func _listen(sounds: SoundSystem, seconds: float) -> void:
	for index: int in ceili(seconds * 60.0):
		sounds._process(1.0 / 60.0)


func test_music_layers_follow_the_intensity() -> void:
	var sounds := SoundSystem.new()
	add_child_autofree(sounds)
	sounds.play_music(WORLD.music)
	assert_eq(sounds.get_layer_volumes(), [0.0, SoundSystem.SILENT_DB, SoundSystem.SILENT_DB] as Array[float])
	sounds.set_intensity(0.5)
	_listen(sounds, 2.0)
	assert_eq(sounds.get_layer_volumes(), [0.0, 0.0, SoundSystem.SILENT_DB] as Array[float], "drums join")
	sounds.set_intensity(1.0)
	_listen(sounds, 2.0)
	assert_eq(sounds.get_layer_volumes(), [0.0, 0.0, 0.0] as Array[float], "everything plays")
	sounds.set_intensity(0.0)
	_listen(sounds, 4.0)
	assert_eq(sounds.get_layer_volumes()[1], SoundSystem.SILENT_DB)


func test_volume_reaches_the_buses() -> void:
	var sounds := SoundSystem.new()
	add_child_autofree(sounds)
	var bus: int = AudioServer.get_bus_index(SoundSystem.MUSIC_BUS)
	sounds.set_bus_volume(SoundSystem.MUSIC_BUS, 0.0)
	assert_true(AudioServer.is_bus_mute(bus))
	sounds.set_bus_volume(SoundSystem.MUSIC_BUS, 1.0)
	assert_false(AudioServer.is_bus_mute(bus))
	assert_almost_eq(AudioServer.get_bus_volume_db(bus), SoundSystem.FULL_VOLUME[SoundSystem.MUSIC_BUS], 0.01)


func test_music_grows_from_lap_to_lap() -> void:
	var director := MusicDirector.new()
	autofree(director)
	director._laps = 5
	director._pace = 1.0
	var last: float = 0.0
	for lap: int in 5:
		director._lap = lap
		assert_gt(director.get_intensity(true, false), last)
		last = director.get_intensity(true, false)
	assert_eq(director.get_intensity(true, true), 1.0, "a star brings everything in")
	assert_eq(director.get_intensity(false, false), 0.0, "pause and title are calm")


func test_effects_reuse_their_emitters() -> void:
	var effects := EffectPlayer.new()
	add_child_autofree(effects)
	var burst: EffectDefinition = load(EFFECTS.path_join("death_burst.tres"))
	for index: int in 10:
		effects.play(burst, Vector2(index, 0))
	assert_eq(effects.get_child_count(), EffectPlayer.COPIES)


func test_camera_returns_after_shaking() -> void:
	var camera := PlayfieldCamera.new()
	add_child_autofree(camera)
	camera.shake(12.0)
	await wait_physics_frames(3)
	assert_ne(camera.offset, Vector2.ZERO)
	await wait_physics_frames(30)
	assert_eq(camera.offset, Vector2.ZERO)
	camera.shake_enabled = false
	camera.shake(12.0)
	await wait_physics_frames(2)
	assert_eq(camera.offset, Vector2.ZERO)


func _distance(first: Color, second: Color) -> float:
	return Vector3(first.r, first.g, first.b).distance_to(Vector3(second.r, second.g, second.b))


## The worlds of the levels and those behind the rifts.
func _get_world_files() -> Array[String]:
	var files: Array[String] = []
	for folder: String in [WORLDS, WORLDS.path_join("rifts")]:
		for file: String in DirAccess.get_files_at(folder):
			files.append(folder.path_join(file))
	return files


func test_every_world_is_complete() -> void:
	var checked: int = 0
	var songs: Dictionary[MusicTrack, bool] = {}
	for file: String in _get_world_files():
		var world := load(file) as WorldTheme
		if world == null:
			continue
		checked += 1
		assert_ne(world.title, "", file)
		var lengths: Array[float] = []
		for layer: AudioStream in world.music.get_layers():
			assert_true((layer as AudioStreamOggVorbis).loop, "%s: music loops" % file)
			lengths.append(layer.get_length())
		assert_almost_eq(lengths.min() as float, lengths.max() as float, 0.02, "%s: layers stay together" % file)
		songs[world.music] = true
		for near: Color in [world.cover, world.cover_highlight, world.body_top]:
			assert_gt(_distance(world.thorn_tip, near), 0.35, "%s: thorns stand out" % file)
		var backdrop: Node = autofree(world.backdrop.instantiate())
		for layer: SceneryLayer in backdrop.find_children("*", "SceneryLayer", true, false):
			assert_eq((layer.get_parent() as Parallax2D).repeat_size.x, SceneryLayer.WIDTH, "%s: %s" % [file, layer.name])
	assert_eq(checked, 30 + RiftBuilder.TOTAL)
	assert_eq(songs.size(), checked, "every world has its own song")


## Drawing errors, for example an outline that crosses itself, count as failures.
func test_every_world_can_be_drawn() -> void:
	for file: String in _get_world_files():
		var world := load(file) as WorldTheme
		if world == null:
			continue
		var stage := WorldStage.new()
		add_child(stage)
		for variation: int in 2:
			stage.show_world(world, variation)
			var block := PlatformSkin.new(Vector2(2400.0, 300.0), world, variation, [false, false, true], false)
			stage.add_child(block)
			await get_tree().process_frame
		stage.free()
	pass_test("all drawn")


func test_scenery_changes_between_levels_of_the_same_world() -> void:
	var stage := WorldStage.new()
	add_child_autofree(stage)
	var seeds: Array[int] = []
	for level: int in [1, 6]:
		stage.show_world(WORLD, level)
		var layer: SceneryLayer = stage.find_children("*", "SceneryLayer", true, false)[0]
		seeds.append(layer.layer_seed)
	assert_ne(seeds[0], seeds[1])


func test_every_piece_type_has_a_view() -> void:
	for type: StringName in PieceTypes.get_all():
		var model: PieceModel = PieceTypes.create_model(PieceSpec.create(type, Rect2i(5, 5, 2, 1), Vector2i(2, 2), 40, 0, &"fruit", 100))
		var view: PieceView = autofree(PieceViews.create(model, WORLD))
		assert_eq(view.position, model.rect.position)


## Drawing errors count as failures.
func test_every_piece_can_be_drawn_in_every_moment() -> void:
	for type: StringName in PieceTypes.get_all():
		for variant: StringName in [&"near", &"step", &"thorns", &"star"]:
			var model: PieceModel = PieceTypes.create_model(PieceSpec.create(type, Rect2i(5, 12, 3, 1), Vector2i(2, 2), 20, 0, variant, 200))
			var view: PieceView = PieceViews.create(model, WORLD)
			add_child(view)
			var player := PlayerProbe.new()
			player.feet = Vector2(6.0 * Playfield.CELL, 840.0)
			player.on_floor = true
			model.bump()
			for index: int in 24:
				for step: int in 3:
					model.step(player, LevelSimulation.DELTA)
				view.sync(0.05)
				await get_tree().process_frame
			view.free()
	pass_test("all drawn")


func _watch(rate: float, seconds: float) -> FrameWatch:
	var watch := FrameWatch.new()
	add_child_autofree(watch)
	watch_signals(watch)
	watch.start()
	watch.set_process(false)
	for index: int in int(rate * seconds):
		watch._process(1.0 / rate)
	return watch


func test_only_lasting_slowness_turns_effects_off() -> void:
	assert_signal_emitted_with_parameters(_watch(30.0, 12.0), "judged", [false])
	assert_signal_emitted_with_parameters(_watch(60.0, 32.0), "judged", [true])
	assert_signal_not_emitted(_watch(30.0, 6.0), "judged")
