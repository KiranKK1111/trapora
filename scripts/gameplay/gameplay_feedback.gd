class_name GameplayFeedback
extends Node
## Answers game events with sound, particles, camera shake and vibration. It never changes the game.

const HARD_LANDING_SPEED: float = 380.0
const STEP_DISTANCE: float = 95.0
const DEATH_SHAKE: float = 13.0
const SLAM_SHAKE: float = 8.0
const BODY_CENTER := Vector2(0.0, -25.0)
const LANTERN_LAMP := Vector2(-12.0, -84.0)

@export_group("Sounds")
@export var jump_sound: SoundCue
@export var land_sound: SoundCue
@export var step_sound: SoundCue
@export var death_sound: SoundCue
@export var respawn_sound: SoundCue
@export var victory_sound: SoundCue
@export var collect_sound: SoundCue
@export var lantern_sound: SoundCue
@export var shield_sound: SoundCue
## Sounds for the events of pieces, by event name.
@export var piece_sounds: Dictionary[StringName, SoundCue]

@export_group("Effects")
@export var jump_effect: EffectDefinition
@export var land_effect: EffectDefinition
@export var death_effects: Array[EffectDefinition]
@export var respawn_effect: EffectDefinition
@export var victory_effect: EffectDefinition
@export var collect_effect: EffectDefinition
@export var lantern_effect: EffectDefinition
@export var piece_effects: Dictionary[StringName, EffectDefinition]

var _session: GameplaySession
var _player: PlayerController
var _effects: EffectPlayer
var _camera: PlayfieldCamera
var _sounds: SoundSystem
var _haptics: Haptics
var _walked: float = 0.0


func setup(session: GameplaySession, player: PlayerController, effects: EffectPlayer, camera: PlayfieldCamera,
		sounds: SoundSystem, haptics: Haptics) -> void:
	_session = session
	_player = player
	_effects = effects
	_camera = camera
	_sounds = sounds
	_haptics = haptics
	player.jumped.connect(_on_jumped)
	player.landed.connect(_on_landed)
	session.player_died.connect(func(_stats: AttemptStats) -> void: _on_died())
	session.player_retried.connect(_on_retried)
	session.level_completed.connect(func(_stats: AttemptStats) -> void: _on_completed())
	session.glimmer_collected.connect(func(_stats: AttemptStats, at: Vector2) -> void: _on_collected(at))
	session.lap_reached.connect(func(_stats: AttemptStats) -> void: _on_lap_reached())
	session.shield_used.connect(_on_shield_used)
	session.piece_event.connect(_on_piece_event)
	for effect: EffectDefinition in death_effects + piece_effects.values() \
			+ [jump_effect, land_effect, respawn_effect, victory_effect, collect_effect, lantern_effect]:
		effects.prepare(effect)


func _physics_process(delta: float) -> void:
	if _player == null or _is_silent() or not _player.is_on_floor() or _player.is_dead():
		return
	_walked += absf(_player.velocity.x) * delta
	if _walked >= STEP_DISTANCE:
		_walked = 0.0
		_sounds.play(step_sound)


## The stroll behind the title only makes a picture.
func _is_silent() -> bool:
	return _session.phase == GameplaySession.Phase.STROLLING


func _on_jumped() -> void:
	if _is_silent():
		return
	_sounds.play(jump_sound)
	_effects.play(jump_effect, _player.position)
	_haptics.play(Haptics.Pulse.JUMP)


func _on_landed(impact_speed: float) -> void:
	_walked = 0.0
	if _is_silent():
		return
	if impact_speed >= HARD_LANDING_SPEED:
		_sounds.play(land_sound)
		_effects.play(land_effect, _player.position)


func _on_died() -> void:
	_sounds.play(death_sound)
	for effect: EffectDefinition in death_effects:
		_effects.play(effect, _player.position + BODY_CENTER)
	_camera.shake(DEATH_SHAKE)
	_haptics.play(Haptics.Pulse.DEATH)


func _on_retried() -> void:
	_sounds.play(respawn_sound)
	_effects.play(respawn_effect, _player.position + BODY_CENTER)


func _on_completed() -> void:
	_sounds.play(victory_sound)
	_effects.play(victory_effect, _player.position + BODY_CENTER)
	_haptics.play(Haptics.Pulse.VICTORY)


func _on_collected(at: Vector2) -> void:
	_sounds.play(collect_sound)
	_effects.play(collect_effect, at)


func _on_lap_reached() -> void:
	_sounds.play(lantern_sound)
	_effects.play(lantern_effect, _player.position + LANTERN_LAMP)
	_haptics.play(Haptics.Pulse.VICTORY)


func _on_shield_used() -> void:
	_sounds.play(shield_sound)
	_effects.play(collect_effect, _player.position + BODY_CENTER)
	_camera.shake(SLAM_SHAKE)
	_haptics.play(Haptics.Pulse.DEATH)


func _on_piece_event(event: StringName, at: Vector2) -> void:
	if piece_sounds.has(event):
		_sounds.play(piece_sounds[event])
	if piece_effects.has(event):
		_effects.play(piece_effects[event], at)
	match event:
		&"bounce", &"stomp", &"spring", &"reveal":
			_haptics.play(Haptics.Pulse.JUMP)
		&"slam":
			_camera.shake(SLAM_SHAKE)
			_haptics.play(Haptics.Pulse.DEATH)
