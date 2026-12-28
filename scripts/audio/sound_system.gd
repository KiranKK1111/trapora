class_name SoundSystem
extends Node
## Plays sounds, the air of a world and music, each on a channel of its own.
##
## The buses are set up in `default_bus_layout.tres`. Movement, traps, interface, cinematic moments and the air all run
## into "Effects", which the sound setting controls. Traps and cinematic moments have a little room around them, the
## music steps back by itself while a cinematic moment sounds, and one limiter guards the output.

const VOICES: int = 8
const PLACED_VOICES: int = 8
const MUSIC_BUS := &"Music"
const EFFECTS_BUS := &"Effects"
const AIR_BUS := &"Ambience"
const CHANNEL_BUSES: Array[StringName] = [&"Movement", &"Traps", &"Interface", &"Cinematic"]
const FADE_TIME: float = 0.8
const AIR_FADE_TIME: float = 1.6
const SILENT_DB: float = -50.0
## A sound this far from the middle of the picture is no longer heard.
const HEARING: float = 2600.0
## The intensity at which a layer begins to be heard, and at which it is at full volume.
const DRIVE_RANGE := Vector2(0.12, 0.45)
const PEAK_RANGE := Vector2(0.55, 0.9)
## Change of intensity per second.
const RISE_RATE: float = 0.55
const FALL_RATE: float = 0.3
## The mix at full volume, in decibels.
const FULL_VOLUME: Dictionary[StringName, float] = { MUSIC_BUS: -9.0, EFFECTS_BUS: -2.0 }
## Music heard through a wall: what is left of it when the hero is lost or the game is paused.
const MUFFLED_HZ: float = 620.0
const CLEAR_HZ: float = 20000.0
## Octaves per second by which the music opens and closes.
const MUFFLE_RATE: float = 7.0

var _voices: Array[AudioStreamPlayer] = []
var _placed: Array[AudioStreamPlayer2D] = []
var _next_voice: int = 0
var _next_placed: int = 0
var _last_variation: Dictionary[SoundCue, int] = {}
var _music := AudioStreamPlayer.new()
## The previous song, which fades out while the new one fades in.
var _old_music := AudioStreamPlayer.new()
var _air := AudioStreamPlayer.new()
var _old_air := AudioStreamPlayer.new()
var _track: MusicTrack
var _layers: AudioStreamSynchronized
var _intensity: float = 0.0
var _wanted_intensity: float = 0.0
var _wanted_tempo: float = 1.0
var _fade: Tween
var _air_fade: Tween
var _is_muffled: bool = false
var _cutoff: float = CLEAR_HZ


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for index: int in VOICES:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	for index: int in PLACED_VOICES:
		var voice := AudioStreamPlayer2D.new()
		voice.max_distance = HEARING
		voice.attenuation = 1.5
		voice.panning_strength = 1.3
		add_child(voice)
		_placed.append(voice)
	for player: AudioStreamPlayer in [_music, _old_music]:
		player.bus = MUSIC_BUS
		add_child(player)
	for player: AudioStreamPlayer in [_air, _old_air]:
		player.bus = AIR_BUS
		add_child(player)


func _process(delta: float) -> void:
	_open_music(delta)
	if _layers == null:
		return
	var rate: float = RISE_RATE if _wanted_intensity > _intensity else FALL_RATE
	_intensity = move_toward(_intensity, _wanted_intensity, rate * delta)
	_music.pitch_scale = move_toward(_music.pitch_scale, _wanted_tempo, delta * 0.4)
	_mix_layers()


## Plays a sound. With a place [param at] in the level it is heard from there: quieter when far, and from its side.
func play(cue: SoundCue, at := Vector2.INF) -> void:
	var stream: AudioStream = cue.variations[_pick_variation(cue)]
	var pitch: float = 1.0 + randf_range(-cue.pitch_variation, cue.pitch_variation)
	var volume: float = cue.volume_db + randf_range(-cue.volume_variation, 0.0)
	if at.is_finite():
		var voice: AudioStreamPlayer2D = _placed[_next_placed]
		_next_placed = (_next_placed + 1) % PLACED_VOICES
		voice.position = at
		voice.stream = stream
		voice.bus = CHANNEL_BUSES[cue.channel]
		voice.volume_db = volume
		voice.pitch_scale = pitch
		voice.play()
		return
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = stream
	voice.bus = CHANNEL_BUSES[cue.channel]
	voice.volume_db = volume
	voice.pitch_scale = pitch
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


## Fades over to the air of a place: wind, leaves, water, fire. It is a loop. Null is silence.
func play_air(air: AudioStream) -> void:
	if _air.stream == air and (_air.playing or air == null):
		return
	var last: AudioStreamPlayer = _air
	_air = _old_air
	_old_air = last
	_air.stream = air
	_air.volume_db = SILENT_DB
	if air != null:
		_air.play()
	if _air_fade != null:
		_air_fade.kill()
	_air_fade = create_tween().set_parallel()
	_air_fade.tween_property(_air, ^"volume_db", 0.0, AIR_FADE_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_air_fade.tween_property(_old_air, ^"volume_db", SILENT_DB, AIR_FADE_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_air_fade.chain().tween_callback(_old_air.stop)


## How lively the music is, from 0 to 1. It gets there gradually.
func set_intensity(intensity: float) -> void:
	_wanted_intensity = clampf(intensity, 0.0, 1.0)


func set_tempo(tempo: float) -> void:
	_wanted_tempo = tempo


## The music sounds as if a door had closed on it. For the moments after a defeat, and for the pause.
func set_muffled(muffled: bool) -> void:
	_is_muffled = muffled


func is_muffled() -> bool:
	return _is_muffled


func get_layer_volumes() -> Array[float]:
	return [0.0, _get_layer_db(DRIVE_RANGE), _get_layer_db(PEAK_RANGE)]


func _open_music(delta: float) -> void:
	var wanted: float = MUFFLED_HZ if _is_muffled else CLEAR_HZ
	if _cutoff == wanted:
		return
	var factor: float = pow(2.0, MUFFLE_RATE * delta)
	_cutoff = minf(_cutoff * factor, wanted) if wanted > _cutoff else maxf(_cutoff / factor, wanted)
	var bus: int = AudioServer.get_bus_index(MUSIC_BUS)
	if bus >= 0 and AudioServer.get_bus_effect_count(bus) > 0:
		var filter: AudioEffectLowPassFilter = AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter
		if filter != null:
			filter.cutoff_hz = _cutoff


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
