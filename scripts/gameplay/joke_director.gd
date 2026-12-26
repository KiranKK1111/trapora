class_name JokeDirector
extends Node
## Times the jokes that are not part of the rules: remarks, screen pranks, and a hero who tumbles through the air.

## The score display falls off its place.
signal score_shaken

const REMARK_HEIGHT: float = 62.0
## A giant is so tall that its remark would cover its own eyes.
const GIANT_REMARK := Vector2(-80.0, -42.0)
const SIDE_REMARK: float = 150.0
const HERO_HEIGHT: float = 104.0
## Remarks stay at least this far below the upper edge of the picture, where the score is.
const TOP_MARGIN: float = 290.0
## Nobody runs this fast. Whoever does was kicked.
const KICKED_SPEED: float = 640.0
const PAUSE: float = 0.9
const FAREWELL_CHANCE: float = 0.7
const TINY_SIZE: float = 0.42
const GIANT_SIZE: float = 1.95
## Someone who falls into a rift becomes smaller and smaller.
const DISTANT_SIZE: float = 0.05

var _session: GameplaySession
var _player: PlayerController
var _screen: PrankScreen
var _bubbles: SpeechBubbles
var _cause: StringName
var _deaths_here: int = 0
var _quiet_for: float = 0.0
var _is_flying: bool = false
var _level_mood := LevelDefinition.Mood.DAY
## The last line of every topic, so that none comes twice in a row.
var _last: Dictionary[StringName, int] = {}


func setup(session: GameplaySession, player: PlayerController, screen: PrankScreen, bubbles: SpeechBubbles) -> void:
	_session = session
	_player = player
	_screen = screen
	_bubbles = bubbles
	session.piece_event.connect(_on_piece_event)
	player.died.connect(func(cause: StringName) -> void: _cause = cause)
	session.player_died.connect(func(_stats: AttemptStats) -> void:
		_deaths_here += 1
		_end_pranks())
	session.player_retried.connect(_on_retried)
	session.lap_reached.connect(func(_stats: AttemptStats) -> void: _deaths_here = 0)
	session.level_started.connect(func(_number: int, level: LevelDefinition, _stats: AttemptStats) -> void:
		_deaths_here = 0
		_level_mood = level.mood
		_screen.is_night_mission = _level_mood == LevelDefinition.Mood.DARK
		_end_pranks())
	session.rift_opened.connect(func() -> void:
		_screen.stop(true)
		_player.tumble()
		_player.joke_size = DISTANT_SIZE)
	session.rift_entered.connect(func(_kind: int, _world: WorldTheme) -> void:
		_deaths_here = 0
		_screen.is_night_mission = false
		_end_pranks())
	session.rift_left.connect(func() -> void: _screen.is_night_mission = _level_mood == LevelDefinition.Mood.DARK)
	session.finale_called.connect(func() -> void: _bubbles.think(_pick(&"finale", BanterLines.BEFORE_FINALE)))
	session.finale_entered.connect(func(_arena: LevelDefinition) -> void:
		_deaths_here = 0
		_screen.is_night_mission = false
		_end_pranks())
	session.player_risen.connect(func(_at: Vector2) -> void: _bubbles.think(_pick(&"risen", BanterLines.AFTER_RISING)))
	session.level_completed.connect(func(_stats: AttemptStats) -> void: _screen.stop())


func _process(delta: float) -> void:
	if _session == null:
		return
	_quiet_for += delta
	_bubbles.hero_at = _player.position - Vector2(0.0, HERO_HEIGHT)
	_bubbles.visible = _session.phase != GameplaySession.Phase.STROLLING
	var was_flying: bool = _is_flying
	_is_flying = absf(_player.velocity.x) > KICKED_SPEED and not _player.perks.is_rushing()
	if _is_flying and not was_flying:
		_player.tumble()
	if _screen.is_busy():
		_screen.shine_on(get_viewport().get_canvas_transform() * (_player.position + GameplayFeedback.BODY_CENTER))
		if _session.phase == GameplaySession.Phase.STROLLING or _session.phase == GameplaySession.Phase.STOPPED:
			_screen.is_night_mission = false
			_end_pranks()


func _end_pranks() -> void:
	_screen.stop(true)
	_player.joke_size = 1.0
	_bubbles.clear()


func _on_piece_event(event: StringName, at: Vector2) -> void:
	match event:
		&"prank_flip":
			_screen.turn_over()
		&"prank_dark":
			_screen.turn_off_light()
		&"prank_dusk":
			_screen.dim_light()
		&"prank_card":
			_screen.announce_victory()
		&"prank_tiny":
			_player.joke_size = TINY_SIZE
		&"prank_giant":
			_player.joke_size = GIANT_SIZE
		&"prank_score":
			score_shaken.emit()
		&"prank_over":
			_screen.stop()
			_player.joke_size = 1.0
	_remark(event, at)


func _remark(event: StringName, at: Vector2) -> void:
	if not BanterLines.has(event) or (_quiet_for < PAUSE and not _bubbles.is_silent()):
		return
	if randi_range(1, 100) <= BanterLines.CHANCES.get(event, 100):
		_quiet_for = 0.0
		if event == &"wake" or event == &"snore":
			at += GIANT_REMARK
		var top: float = (get_viewport().get_canvas_transform().affine_inverse() * Vector2(0.0, TOP_MARGIN)).y
		at.y -= REMARK_HEIGHT
		if at.y < top:
			# Beside the speaker, or the remark would cover it.
			at = Vector2(at.x + SIDE_REMARK, top)
		_bubbles.say(_pick(event, BanterLines.get_lines(event)), at)


func _on_retried() -> void:
	if randf() < FAREWELL_CHANCE:
		_bubbles.think(_pick(_cause, BanterLines.get_farewell(_cause, _deaths_here)))


func _pick(topic: StringName, lines: Array[String]) -> String:
	var index: int = randi_range(0, lines.size() - 1)
	if index == _last.get(topic, -1):
		index = (index + 1) % lines.size()
	_last[topic] = index
	return lines[index]
