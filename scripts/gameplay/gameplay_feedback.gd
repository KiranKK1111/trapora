class_name GameplayFeedback
extends Node
## Answers game events with sound, particles, camera shake and vibration. It never changes the game.

const HARD_LANDING_SPEED: float = 380.0
const STEP_DISTANCE: float = 95.0
const DUST_SPEED: float = 260.0
## Losing this much speed per second counts as braking hard.
const SKID_DROP: float = 2600.0
const SKID_PAUSE: float = 0.4
const DEATH_SHAKE: float = 13.0
const SLAM_SHAKE: float = 8.0
const BODY_CENTER := Vector2(0.0, -25.0)
## Swimmers breathe out now and then.
const BREATH_TIME: float = 1.7
const MOUTH := Vector2(12.0, -48.0)
## The ground of a shaky mission trembles at irregular intervals.
const QUAKE_TIME: float = 3.4
const QUAKE_SHAKE: float = 7.0
const LANTERN_LAMP := Vector2(-12.0, -84.0)

@export_group("Sounds")
@export var jump_sound: SoundCue
@export var land_sound: SoundCue
@export var step_sound: SoundCue
## Steps on other ground than earth, by [method WorldTheme.get_surface].
@export var surface_steps: Dictionary[StringName, SoundCue]
@export var thud_sound: SoundCue
@export var death_sound: SoundCue
@export var respawn_sound: SoundCue
@export var victory_sound: SoundCue
@export var collect_sound: SoundCue
@export var lantern_sound: SoundCue
@export var shield_sound: SoundCue
@export var power_sound: SoundCue
@export var spark_sound: SoundCue
@export var thunder_sound: SoundCue
@export var rush_sound: SoundCue
@export var escape_sound: SoundCue
@export var bubble_sound: SoundCue
@export var quake_sound: SoundCue
@export var risen_sound: SoundCue
## Sounds for the events of pieces, by event name.
@export var piece_sounds: Dictionary[StringName, SoundCue]

@export_group("Effects")
@export var jump_effect: EffectDefinition
@export var land_effect: EffectDefinition
@export var step_effect: EffectDefinition
@export var skid_effect: EffectDefinition
@export var death_effects: Array[EffectDefinition]
@export var respawn_effect: EffectDefinition
@export var victory_effect: EffectDefinition
@export var collect_effect: EffectDefinition
@export var lantern_effect: EffectDefinition
@export var power_effect: EffectDefinition
@export var thunder_effect: EffectDefinition
@export var bubble_effect: EffectDefinition
@export var piece_effects: Dictionary[StringName, EffectDefinition]

var _session: GameplaySession
var _player: PlayerController
var _effects: EffectPlayer
var _camera: PlayfieldCamera
var _sounds: SoundSystem
var _haptics: Haptics
var _walked: float = 0.0
var _step: SoundCue
var _last_speed: float = 0.0
var _skid_wait: float = 0.0
var _breath: float = 0.0
var _is_quaking: bool = false
var _until_quake: float = QUAKE_TIME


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
	session.power_changed.connect(_on_power_changed)
	session.rush_changed.connect(_on_rush_changed)
	session.spark_thrown.connect(func(_at: Vector2) -> void: sounds.play(spark_sound))
	session.thunder_struck.connect(_on_thunder_struck)
	session.rift_escaped.connect(func(_stats: AttemptStats) -> void: _on_escaped())
	session.piece_event.connect(_on_piece_event)
	session.catch_event.connect(_on_catch_event)
	session.level_started.connect(func(number: int, level: LevelDefinition, _stats: AttemptStats) -> void:
		_is_quaking = level.mood == LevelDefinition.Mood.QUAKE
		_walk_on(session.get_world(number)))
	session.rift_entered.connect(func(_kind: int, world: WorldTheme) -> void: _walk_on(world))
	session.rift_left.connect(func() -> void: _walk_on(session.get_world(session.level_number)))
	_step = step_sound
	session.player_risen.connect(func(at: Vector2) -> void:
		sounds.play(risen_sound)
		effects.play(victory_effect, at + BODY_CENTER))
	for effect: EffectDefinition in death_effects + piece_effects.values() \
			+ [jump_effect, land_effect, step_effect, skid_effect, respawn_effect, victory_effect, collect_effect, lantern_effect, power_effect, thunder_effect, bubble_effect]:
		effects.prepare(effect)


func _physics_process(delta: float) -> void:
	if _player == null or _is_silent() or _player.is_dead():
		return
	if _is_quaking and _session.phase == GameplaySession.Phase.PLAYING and not _session.is_in_rift():
		_quake(delta)
	if _player.in_water:
		_breathe(delta)
	if not _player.is_on_floor() or _player.in_water:
		return
	var speed: float = absf(_player.velocity.x)
	_walked += speed * delta
	if _walked >= STEP_DISTANCE:
		_walked = 0.0
		_sounds.play(_step)
		if speed > DUST_SPEED:
			_effects.play(step_effect, _player.position)
	# Stopping from a run throws up dust in front of the heels.
	if _last_speed - speed > SKID_DROP * delta and _last_speed > DUST_SPEED and _skid_wait <= 0.0:
		_skid_wait = SKID_PAUSE
		_effects.play(skid_effect, _player.position + Vector2(signf(_player.velocity.x) * 14.0, 0.0))
	_skid_wait -= delta
	_last_speed = speed


## Steps sound like the ground of the world.
func _walk_on(world: WorldTheme) -> void:
	_step = surface_steps.get(world.get_surface(), step_sound)


func _quake(delta: float) -> void:
	_until_quake -= delta
	if _until_quake <= 0.0:
		_until_quake = QUAKE_TIME * randf_range(0.6, 1.5)
		_sounds.play(quake_sound)
		_camera.shake(QUAKE_SHAKE)


func _breathe(delta: float) -> void:
	_breath += delta
	if _breath >= BREATH_TIME:
		_breath = 0.0
		_sounds.play(bubble_sound)
		_effects.play(bubble_effect, _player.position + MOUTH)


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
		_camera.dip(clampf((impact_speed - HARD_LANDING_SPEED) / 60.0, 2.0, 9.0))


## Whoever was caught leaves later, with [method _on_catch_event].
func _on_died() -> void:
	_sounds.set_muffled(true)
	if _player.prey != null:
		_camera.shake(SLAM_SHAKE)
		_haptics.play(Haptics.Pulse.DEATH)
		return
	# A fall into the deep: nothing bursts, the hero is simply gone.
	_sounds.play(death_sound)
	_camera.shake(DEATH_SHAKE * 0.4)
	_haptics.play(Haptics.Pulse.DEATH)


func _on_catch_event(event: StringName, at: Vector2) -> void:
	if event == &"lost":
		_sounds.play(death_sound)
		_haptics.play(Haptics.Pulse.DEATH)
	elif event == &"thud":
		# The body comes down.
		_sounds.play(thud_sound)
		_effects.play(land_effect, at + Vector2(0.0, 8.0))
	else:
		_on_piece_event(event, at)


func _on_retried() -> void:
	_sounds.set_muffled(false)
	_sounds.play(respawn_sound)
	_effects.play(respawn_effect, _player.position + BODY_CENTER)


func _on_completed() -> void:
	_sounds.play(victory_sound)
	_effects.play(victory_effect, _player.position + BODY_CENTER)
	_haptics.play(Haptics.Pulse.VICTORY)


func _on_escaped() -> void:
	_sounds.play(escape_sound)
	_effects.play(victory_effect, _player.position + BODY_CENTER)
	_haptics.play(Haptics.Pulse.VICTORY)


func _on_collected(at: Vector2) -> void:
	_sounds.play(collect_sound)
	_effects.play(collect_effect, at)


func _on_lap_reached() -> void:
	_sounds.play(lantern_sound)
	_effects.play(lantern_effect, _player.position + LANTERN_LAMP)
	_haptics.play(Haptics.Pulse.VICTORY)


func _on_power_changed(_power: PlayerPerks.Power, is_gain: bool) -> void:
	if is_gain:
		_sounds.play(power_sound)
		_effects.play(power_effect, _player.position + BODY_CENTER)
		_haptics.play(Haptics.Pulse.VICTORY)
		return
	_sounds.play(shield_sound)
	_effects.play(collect_effect, _player.position + BODY_CENTER)
	_camera.shake(SLAM_SHAKE)
	_haptics.play(Haptics.Pulse.DEATH)


func _on_rush_changed(is_rushing: bool) -> void:
	if is_rushing:
		_sounds.play(rush_sound)
		_effects.play(victory_effect, _player.position + BODY_CENTER)
		_haptics.play(Haptics.Pulse.VICTORY)


func _on_thunder_struck(at: Vector2) -> void:
	_sounds.play(thunder_sound)
	_effects.play(thunder_effect, at)
	_camera.shake(SLAM_SHAKE)


func _on_piece_event(event: StringName, at: Vector2) -> void:
	if piece_sounds.has(event):
		# Heard from where it happens.
		_sounds.play(piece_sounds[event], at)
	if piece_effects.has(event):
		_effects.play(piece_effects[event], at)
	match event:
		&"bounce", &"stomp", &"spring", &"reveal":
			_haptics.play(Haptics.Pulse.JUMP)
		&"splash", &"bite", &"snap":
			_haptics.play(Haptics.Pulse.JUMP)
		&"slip", &"sneeze", &"boo", &"launch", &"puff_up", &"surge", &"boss_land", &"pop", &"strike", &"clank":
			_camera.shake(SLAM_SHAKE * 0.6)
			_haptics.play(Haptics.Pulse.JUMP)
		&"slam", &"punch", &"zap", &"boss_crash", &"boss_hurt", &"boom", &"piano", &"caught":
			_camera.shake(SLAM_SHAKE)
			_haptics.play(Haptics.Pulse.DEATH)
		&"rift", &"doom", &"boil", &"boss_down":
			_camera.shake(DEATH_SHAKE)
			_haptics.play(Haptics.Pulse.DEATH)
		&"bounty", &"rewind", &"swap", &"portal":
			_haptics.play(Haptics.Pulse.VICTORY)
