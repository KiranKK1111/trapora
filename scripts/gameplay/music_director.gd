class_name MusicDirector
extends Node
## Decides how lively the music is: it grows from lap to lap, jumps up with combos and power, and calms down after a death.

const FIRST_LAP: float = 0.3
const LAST_LAP: float = 0.72
const STANDING_STILL: float = 0.18
const EXCITEMENT_FADE: float = 0.16
const STAR_TEMPO: float = 1.1
const RIFT: float = 0.8
const DEATH_CALM_TIME: float = 1.2

var _session: GameplaySession
var _player: PlayerController
var _sounds: SoundSystem
var _laps: int = 1
var _lap: int = 0
var _excitement: float = 0.0
var _is_in_rift: bool = false
var _calm_time: float = 0.0
## Follows the running speed slowly, so a short stop changes nothing.
var _pace: float = 0.0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(session: GameplaySession, player: PlayerController, sounds: SoundSystem) -> void:
	_session = session
	_player = player
	_sounds = sounds
	session.level_started.connect(func(_number: int, level: LevelDefinition, stats: AttemptStats) -> void:
		_is_in_rift = false
		_laps = level.get_lap_count()
		_lap = stats.lap)
	session.lap_reached.connect(func(stats: AttemptStats) -> void:
		_lap = stats.lap
		_excite(0.35))
	session.rift_entered.connect(func(_kind: int, _world: WorldTheme) -> void: _is_in_rift = true)
	session.finale_entered.connect(func(_arena: LevelDefinition) -> void: _is_in_rift = true)
	session.rift_left.connect(func() -> void: _is_in_rift = false)
	session.points_scored.connect(func(_stats: AttemptStats, _points: int, combo: int, _at: Vector2) -> void: _excite(0.1 * combo))
	session.player_died.connect(func(_stats: AttemptStats) -> void:
		_calm_time = DEATH_CALM_TIME
		_excitement = 0.0)


func _process(delta: float) -> void:
	if _session == null:
		return
	_excitement = maxf(_excitement - EXCITEMENT_FADE * delta, 0.0)
	_calm_time = maxf(_calm_time - delta, 0.0)
	_pace = lerpf(_pace, minf(absf(_player.velocity.x) / 300.0, 1.0), 1.0 - exp(-delta * 0.8))
	var is_playing: bool = _session.phase == GameplaySession.Phase.PLAYING and not get_tree().paused
	var is_shining: bool = is_playing and _player.perks.is_rushing()
	_sounds.set_tempo(STAR_TEMPO if is_shining else 1.0)
	_sounds.set_intensity(get_intensity(is_playing, is_shining))


func get_intensity(is_playing: bool, is_shining: bool) -> float:
	if is_shining:
		return 1.0
	if not is_playing or _calm_time > 0.0:
		return 0.0
	if _is_in_rift:
		return RIFT + _excitement
	var progress: float = float(_lap) / maxi(_laps - 1, 1)
	return lerpf(FIRST_LAP, LAST_LAP, progress) - STANDING_STILL * (1.0 - _pace) + _excitement


func _excite(amount: float) -> void:
	_excitement = minf(_excitement + amount, 0.5)
