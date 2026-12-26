class_name PlayerView
extends Node2D
## Draws the chosen hero with everything that power and stars add. All poses come from [HeroAnimator].

## Heroes are drawn on a grid a little larger than the game's.
const SIZE: float = HeroAnimator.SIZE
## A stronger player looks bigger, but touches nothing more than before.
const POWER_SIZE: float = 0.035
const TURN_SPEED: float = 20.0
const RECOVER_TIME: float = 0.2
const POP_TIME: float = 0.12
const TUMBLE_TIME: float = 0.42
const BODY := Vector2(0.0, -34.0)
const TRAIL_POINTS: int = 18
const TRAIL_SPACING: float = 11.0
## The star rush blinks for its last seconds.
const WARNING_TIME: float = 2.5
const POWER_COLORS: Array[Color] = [Color.TRANSPARENT, Color("ff7f9f"), Color("ff9a3a"), Color("7fd8ff"), Color("b88aff"), Color("ffd84a"), Color("ff5a3a")]
const RAINBOW: Array[Color] = [Color("ff5f7a"), Color("ffa83a"), Color("ffe84a"), Color("5fe88a"), Color("5fb8ff"), Color("b87aff")]

var _state := PlayerStateMachine.State.IDLE
var _rig: HeroRig
var _facing: float = 1.0
## Smoothly between -1 and 1, so the hero turns like a page.
var _look: float = 1.0
var _time: float = 0.0
var _size: float = 1.0
var _trail := PackedVector2Array()
var _tween: Tween
## Seconds left of a somersault.
var _tumble: float = 0.0

@onready var _player: PlayerController = get_parent()
@onready var _hero: Node2D = %Hero


func _ready() -> void:
	_player.state_changed.connect(_on_state_changed)
	_player.spawned.connect(_on_spawned)
	_player.hero_changed.connect(_change_hero)
	_player.tumbled.connect(func() -> void: _tumble = TUMBLE_TIME)
	_hero.draw.connect(func() -> void: _rig.draw_on(_hero))
	_change_hero()


func _process(delta: float) -> void:
	if not visible or _rig == null:
		return
	var speed: Vector2 = _player.velocity
	_time += delta
	if absf(speed.x) > TURN_SPEED:
		_facing = signf(speed.x)
	_look = move_toward(_look, _facing, delta * 14.0)
	_size = lerpf(_size, (1.0 + POWER_SIZE * _player.perks.power) * _player.joke_size, 1.0 - exp(-delta * 9.0))
	_rig.animator.advance(speed.x * _facing, -speed.y, _player.is_on_floor(), _player.perks.is_rushing(),
			_state == PlayerStateMachine.State.VICTORY, delta, _player.is_swimming())
	_rig.update()
	_hero.scale = Vector2(_look if absf(_look) > 0.12 else 0.12 * _facing, 1.0) * SIZE * _size
	_tumble = maxf(_tumble - delta, 0.0)
	var spin: float = -TAU * _tumble / TUMBLE_TIME * _facing
	_hero.rotation = spin
	_hero.position = BODY * _size - (BODY * _size).rotated(spin)
	_hero.modulate.a = 0.35 if fmod(_player.perks.recovery_time, 0.16) > 0.08 else 1.0
	_hero.queue_redraw()
	_leave_trail()
	queue_redraw()


func _draw() -> void:
	var perks: PlayerPerks = _player.perks
	if _state == PlayerStateMachine.State.DEAD:
		return
	var batch := PolygonBatch.new()
	var is_blinked_out: bool = perks.star_time < WARNING_TIME and fmod(perks.star_time, 0.24) < 0.1
	if perks.is_rushing() and not is_blinked_out:
		_add_trail(batch)
		_add_star_light(batch)
	elif perks.has(PlayerPerks.Power.PHOENIX):
		_add_rays(batch, 16, 36.0, 58.0, func(index: int) -> Color: return Color(1.0, 0.35 + 0.4 * (index % 2), 0.15, 0.6))
	elif perks.has(PlayerPerks.Power.LEGEND):
		_add_rays(batch, 12, 34.0, 50.0, func(_index: int) -> Color: return Color(1.0, 0.85, 0.35, 0.5))
	if perks.power > PlayerPerks.Power.NONE:
		_add_aura(batch, perks.power)
	if _player.is_on_floor() and not _player.is_on_light:
		batch.add(OrganicShape.ellipse(Vector2(0.0, 1.0), Vector2(20.0, 4.0)), Color(0.02, 0.02, 0.08, 0.35))
	batch.draw_on(self)


## A pulsing light with one circling heart of light for every hit the player can take.
func _add_aura(batch: PolygonBatch, power: int) -> void:
	var color: Color = POWER_COLORS[power]
	var pulse: float = 1.0 + 0.05 * sin(_time * 4.0)
	for ring: Vector2 in [Vector2(46.0, 0.1), Vector2(38.0, 0.13), Vector2(30.0, 0.16)]:
		batch.add(OrganicShape.ellipse(BODY, Vector2(ring.x * 0.86, ring.x * 1.12) * pulse * _size, 0.0, 24), Color(color, ring.y))
	for index: int in power:
		var angle: float = _time * 2.4 + TAU * index / power
		var at: Vector2 = BODY + Vector2(cos(angle) * 40.0, sin(angle) * 13.0 + 6.0 * sin(_time * 3.0 + index)) * _size
		var orb: Color = POWER_COLORS[index + 1]
		batch.add(OrganicShape.ellipse(at, Vector2(9.0, 9.0), 0.0, 12), Color(orb, 0.35))
		batch.add(OrganicShape.ellipse(at, Vector2(5.0, 5.0), 0.0, 12), orb)
		batch.add(OrganicShape.ellipse(at + Vector2(-1.4, -1.6), Vector2(1.7, 1.7), 0.0, 8), Color.WHITE)


func _add_star_light(batch: PolygonBatch) -> void:
	_add_rays(batch, 12, 42.0, 68.0, func(index: int) -> Color:
		return Color.from_hsv(fposmod(_time * 0.7 + index / 12.0, 1.0), 0.5, 1.0, 0.8))
	batch.add(OrganicShape.ellipse(BODY, Vector2(44.0, 52.0)), Color(1.0, 0.97, 0.75, 0.55))
	if _player.is_on_light:
		for index: int in RAINBOW.size():
			batch.add_line(Vector2(-95.0, 2.0 + index * 5.0), Vector2(70.0, 2.0 + index * 5.0), RAINBOW[index], 5.4)


func _add_rays(batch: PolygonBatch, count: int, inner: float, outer: float, get_color: Callable) -> void:
	for index: int in count:
		var direction := Vector2.from_angle(TAU * index / count + _time * 1.6)
		var side: Vector2 = direction.orthogonal() * 6.5
		var tip: float = outer + 7.0 * sin(_time * 9.0 + index * 2.0)
		var color: Color = get_color.call(index)
		batch.add(PackedVector2Array([BODY + direction * inner * 0.5 + side, BODY + direction * tip, BODY + direction * inner * 0.5 - side]), color)


## A rainbow along the way the player came.
func _add_trail(batch: PolygonBatch) -> void:
	for index: int in range(1, _trail.size()):
		var from: Vector2 = _trail[index - 1] - _player.position + BODY
		var to: Vector2 = _trail[index] - _player.position + BODY
		var fade: float = 1.0 - float(index) / TRAIL_POINTS
		for band: int in RAINBOW.size():
			var y: float = (band - 2.5) * 8.0 * (0.5 + 0.5 * fade)
			batch.add_line(from + Vector2(0.0, y), to + Vector2(0.0, y), Color(RAINBOW[band], fade * 0.85), 8.6 * (0.5 + 0.5 * fade))


func _leave_trail() -> void:
	if not _player.perks.is_rushing():
		_trail.clear()
	elif _trail.is_empty() or _trail[0].distance_to(_player.position) >= TRAIL_SPACING:
		_trail.insert(0, _player.position)
		if _trail.size() > TRAIL_POINTS:
			_trail.resize(TRAIL_POINTS)


func _change_hero() -> void:
	if _player.hero != null:
		_rig = HeroRig.new(_player.hero)


func _on_spawned() -> void:
	modulate = Color.WHITE
	_tumble = 0.0
	_facing = 1.0
	_trail.clear()
	_pop(Vector2(0.4, 0.4))


func _on_state_changed(state: PlayerStateMachine.State) -> void:
	_state = state
	match state:
		PlayerStateMachine.State.JUMP:
			_pop(Vector2(0.88, 1.14))
		PlayerStateMachine.State.LAND:
			_pop(Vector2(1.16, 0.84))
		PlayerStateMachine.State.VICTORY:
			_pop(Vector2(1.2, 1.2))
		PlayerStateMachine.State.DEAD:
			_restart_tween().set_parallel()
			_tween.tween_property(self, ^"scale", Vector2(1.5, 1.5), POP_TIME)
			_tween.tween_property(self, ^"modulate:a", 0.0, POP_TIME)


func _pop(from: Vector2) -> void:
	scale = from
	_restart_tween().tween_property(self, ^"scale", Vector2.ONE, RECOVER_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _restart_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween
