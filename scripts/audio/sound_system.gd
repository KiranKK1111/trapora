class_name SoundSystem
extends Node
## Plays sound effects and music.

const VOICES: int = 8
const MUSIC_BUS := &"Music"
const EFFECTS_BUS := &"Effects"
const FADE_TIME: float = 0.8
const SILENT_DB: float = -50.0
## The intensity at which a layer begins to be heard, and at which it is at full volume.
const DRIVE_RANGE := Vector2(0.12, 0.45)
const PEAK_RANGE := Vector2(0.55, 0.9)
## Change of intensity per second.
const RISE_RATE: float = 0.55
const FALL_RATE: float = 0.3
## The mix at full volume, in decibels.
const FULL_VOLUME: Dictionary[StringName, float] = { MUSIC_BUS: -6.0, EFFECTS_BUS: 0.0 }

var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _last_variation: Dictionary[SoundCue, int] = {}
var _music := AudioStreamPlayer.new()
## The previous song, which fades out while the new one fades in.
var _old_music := AudioStreamPlayer.new()
var _track: MusicTrack
var _layers: AudioStreamSynchronized
var _intensity: float = 0.0
var _wanted_intensity: float = 0.0
var _wanted_tempo: float = 1.0
var _fade: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for index: int in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = EFFECTS_BUS
		add_child(voice)
		_voices.append(voice)
	for player: AudioStreamPlayer in [_music, _old_music]:
		player.bus = MUSIC_BUS
		add_child(player)


func _process(delta: float) -> void:
	if _layers == null:
		return
	var rate: float = RISE_RATE if _wanted_intensity > _intensity else FALL_RATE
	_intensity = move_toward(_intensity, _wanted_intensity, rate * delta)
	_music.pitch_scale = move_toward(_music.pitch_scale, _wanted_tempo, delta * 0.4)
	_mix_layers()


func play(cue: SoundCue) -> void:
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = cue.variations[_pick_variation(cue)]
	voice.volume_db = cue.volume_db
	voice.pitch_scale = 1.0 + randf_range(-cue.pitch_variation, cue.pitch_variation)
	voice.play()


## Fades over to a song. Does nothing when it is already playing.
func play_music(track: MusicTrack) -> void:
	if _track == track and _music.playing:
		return
	_track = track
	var last: AudioStreamPlayer = _music
	_music = _old_music
	_old_music = last
	_layers = AudioStreamSynchronized.new()
	var streams: Array[AudioStream] = track.get_layers()
	_layers.stream_count = streams.size()
	for index: int in streams.size():
		_layers.set_sync_stream(index, streams[index])
	_mix_layers()
	_music.stream = _layers
	_music.volume_db = SILENT_DB
	_music.pitch_scale = 1.0
	_music.play()
	if _fade != null:
		_fade.kill()
	_fade = create_tween().set_parallel()
	_fade.tween_property(_music, ^"volume_db", 0.0, FADE_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	_fade.tween_property(_old_music, ^"volume_db", SILENT_DB, FADE_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	_fade.chain().tween_callback(_old_music.stop)


## How lively the music is, from 0 to 1. It gets there gradually.
func set_intensity(intensity: float) -> void:
	_wanted_intensity = clampf(intensity, 0.0, 1.0)


func set_tempo(tempo: float) -> void:
	_wanted_tempo = tempo


func get_layer_volumes() -> Array[float]:
	return [0.0, _get_layer_db(DRIVE_RANGE), _get_layer_db(PEAK_RANGE)]


func _mix_layers() -> void:
	var volumes: Array[float] = get_layer_volumes()
	for index: int in volumes.size():
		_layers.set_sync_stream_volume(index, volumes[index])


func _get_layer_db(between: Vector2) -> float:
	return maxf(linear_to_db(smoothstep(between.x, between.y, _intensity)), SILENT_DB)


## [param volume] goes from 0, which is silent, to 1.
func set_bus_volume(bus: StringName, volume: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, volume <= 0.0)
	AudioServer.set_bus_volume_db(index, FULL_VOLUME[bus] + linear_to_db(maxf(volume, 0.01)))


func _pick_variation(cue: SoundCue) -> int:
	var count: int = cue.variations.size()
	var choice: int = randi() % count
	if count > 1 and choice == _last_variation.get(cue, -1):
		choice = (choice + 1) % count
	_last_variation[cue] = choice
	return choice
