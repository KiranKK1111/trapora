extends GutTest
## The mix of the redesign: every sound on its channel, heard from its place, with air around it.

const CUES: String = "res://resources/audio"
const AIRS: String = "res://assets/audio/ambience"


func _create() -> SoundSystem:
	var sounds := SoundSystem.new()
	add_child_autofree(sounds)
	return sounds


func test_every_channel_has_a_bus_that_runs_into_the_sound_setting() -> void:
	for bus: StringName in SoundSystem.CHANNEL_BUSES + ([SoundSystem.AIR_BUS] as Array[StringName]):
		var index: int = AudioServer.get_bus_index(bus)
		assert_gt(index, 0, String(bus))
		assert_eq(AudioServer.get_bus_send(index), SoundSystem.EFFECTS_BUS, "%s is controlled by the sound setting" % bus)
	assert_eq(SoundSystem.CHANNEL_BUSES.size(), SoundCue.Channel.size())
	var music: int = AudioServer.get_bus_index(SoundSystem.MUSIC_BUS)
	assert_true(AudioServer.get_bus_effect(music, 0) is AudioEffectLowPassFilter, "the music can be muffled")
	var duck: AudioEffectCompressor = AudioServer.get_bus_effect(music, 1) as AudioEffectCompressor
	assert_eq(duck.sidechain, &"Cinematic", "and steps back for great moments")
	assert_true(AudioServer.get_bus_effect(0, 0) is AudioEffectHardLimiter, "nothing can clip")


func test_cues_are_spread_over_the_channels() -> void:
	var counts: Dictionary[int, int] = {}
	for file: String in DirAccess.get_files_at(CUES):
		var cue: SoundCue = load(CUES.path_join(file))
		counts[cue.channel] = (counts.get(cue.channel, 0) as int) + 1
		assert_between(cue.volume_db, -20.0, 6.0, file)
	for channel: int in SoundCue.Channel.size():
		assert_gt(counts.get(channel, 0) as int, 5, "channel %d" % channel)
	assert_eq((load(CUES.path_join("step.tres")) as SoundCue).channel, SoundCue.Channel.MOVEMENT)
	assert_eq((load(CUES.path_join("death.tres")) as SoundCue).channel, SoundCue.Channel.CINEMATIC)
	assert_eq((load(CUES.path_join("click.tres")) as SoundCue).channel, SoundCue.Channel.INTERFACE)
	for surface: String in ["step", "step_stone", "step_wood", "step_sand"]:
		assert_eq((load(CUES.path_join(surface + ".tres")) as SoundCue).variations.size(), 4, "four different steps on " + surface)


func test_a_sound_with_a_place_is_heard_from_there() -> void:
	var sounds: SoundSystem = _create()
	var cue: SoundCue = load(CUES.path_join("slam.tres"))
	sounds.play(cue, Vector2(900.0, 400.0))
	var placed: AudioStreamPlayer2D = sounds.get_child(SoundSystem.VOICES)
	assert_true(placed.playing)
	assert_eq(placed.position, Vector2(900.0, 400.0))
	assert_eq(placed.bus, &"Traps")
	sounds.play(load(CUES.path_join("jump.tres")) as SoundCue)
	var plain: AudioStreamPlayer = sounds.get_child(0)
	assert_true(plain.playing)
	assert_eq(plain.bus, &"Movement")


func test_every_world_has_air_and_ground_to_walk_on() -> void:
	var main: Main = (load("res://scenes/bootstrap/main.tscn") as PackedScene).instantiate()
	var worlds: Array[WorldTheme] = []
	for path: String in main.worlds + main.rift_worlds:
		worlds.append(load(path) as WorldTheme)
	main.free()
	assert_eq(worlds.size(), 36)
	var airs: Dictionary[String, bool] = {}
	for world: WorldTheme in worlds:
		var air: AudioStreamOggVorbis = world.load_air()
		assert_true(air.loop, world.title)
		assert_almost_eq(air.get_length(), 20.0, 0.1, world.title)
		airs[air.resource_path] = true
		assert_has(["soft", "stone", "wood", "sand"], String(world.get_surface()), world.title)
	assert_gt(airs.size(), 7, "the worlds do not all sound alike")
	assert_eq(worlds[0].load_air(true).resource_path, AIRS.path_join("rain.ogg"), "a storm sounds like rain everywhere")


func test_the_air_of_a_world_fades_over_to_the_next() -> void:
	var sounds: SoundSystem = _create()
	var forest: AudioStream = load(AIRS.path_join("forest.ogg"))
	var sea: AudioStream = load(AIRS.path_join("sea.ogg"))
	sounds.play_air(forest)
	sounds.play_air(sea)
	var playing: int = 0
	for child: Node in sounds.get_children():
		var player: AudioStreamPlayer = child as AudioStreamPlayer
		if player != null and player.bus == SoundSystem.AIR_BUS and player.playing:
			playing += 1
	assert_eq(playing, 2, "both are heard while one gives way to the other")


func test_music_is_muffled_when_the_hero_is_lost_and_opens_again() -> void:
	var sounds: SoundSystem = _create()
	var filter: AudioEffectLowPassFilter = AudioServer.get_bus_effect(AudioServer.get_bus_index(SoundSystem.MUSIC_BUS), 0)
	sounds.set_muffled(true)
	await wait_seconds(1.0)
	assert_almost_eq(filter.cutoff_hz, SoundSystem.MUFFLED_HZ, 1.0)
	sounds.set_muffled(false)
	await wait_seconds(1.0)
	assert_almost_eq(filter.cutoff_hz, SoundSystem.CLEAR_HZ, 1.0)
