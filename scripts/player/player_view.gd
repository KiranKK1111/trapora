class_name PlayerView
extends Node2D
## Draws the chosen hero with everything that power and stars add. All poses come from [HeroAnimator].

## Heroes are drawn on a grid a little larger than the game's.
const SIZE: float = HeroAnimator.SIZE
## A stronger player looks bigger, but touches nothing more than before.
const POWER_SIZE: float = 0.035
const TURN_SPEED: float = 20.0
const FADE_TIME: float = 0.3
const TUMBLE_TIME: float = 0.42
const BODY := Vector2(0.0, -40.0)
const TRAIL_POINTS: int = 18
## How much of the light of the world falls on the hero.
const AIR_SHARE: float = 0.3
const TRAIL_SPACING: float = 11.0
## The star rush blinks for its last seconds.
const WARNING_TIME: float = 2.5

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
var _wisp := Wisp.new()
var _recovery: float = 0.0

@onready var _player: PlayerController = get_parent()
@onready var _hero: Node2D = %Hero


func _ready() -> void:
	_player.state_changed.connect(_on_state_changed)
	_player.spawned.connect(_on_spawned)
	_player.hero_changed.connect(_change_hero)
	_player.air_changed.connect(_show_air)
	_player.tumbled.connect(func() -> void: _tumble = TUMBLE_TIME)
	_hero.material = HeroMesh.create_paint()
	_hero.draw.connect(func() -> void: _rig.draw_on(_hero))
	_change_hero()
	_show_air()
	add_child(_wisp)


func _process(delta: float) -> void:
	if not visible or _rig == null:
		return
	_wisp.is_lit = _state != PlayerStateMachine.State.DEAD
	if _player.prey != null:
		_wisp.feet = _player.prey.at + Vector2(0.0, 40.0)
		_show_prey(delta)
		return
	_wisp.feet = _player.global_position
	WorldLight.hero_at = _player.global_position + BODY
	_wisp.facing = _facing
	_wisp.power = _player.perks.power
	_wisp.is_blazing = _player.perks.is_rushing()
	_wisp.tint = WorldLight.EMBER_CORE if _player.perks.has(PlayerPerks.Power.PHOENIX) else WorldLight.GOLD if _player.perks.has(PlayerPerks.Power.LEGEND) else Wisp.WARM
	var speed: Vector2 = _player.velocity
	_time += delta
	if absf(speed.x) > TURN_SPEED:
		_facing = signf(speed.x)
	# A turn is a step, not a spin: the figure is mirrored at once and never seen edge on, like a sheet of paper.
	_look = _facing
	_size = lerpf(_size, (1.0 + POWER_SIZE * _player.perks.power) * _player.joke_size, 1.0 - exp(-delta * 9.0))
	_rig.animator.advance(speed.x * _facing, -speed.y, _player.is_on_floor(), _player.perks.is_rushing(),
			_state == PlayerStateMachine.State.VICTORY, delta, _player.is_swimming())
	_rig.update()
	_hero.scale = Vector2(_look, 1.0) * SIZE * _size
	_tumble = maxf(_tumble - delta, 0.0)
	var spin: float = -TAU * _tumble / TUMBLE_TIME * _facing
	_hero.rotation = spin
	_hero.position = BODY * _size - (BODY * _size).rotated(spin)
	_show_recovery()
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
	if _player.is_on_light:
		# The light carries the hero across a pit.
		batch.add_line(Vector2(-90.0, 3.0), Vector2(64.0, 3.0), Color(WorldLight.GOLD, 0.35), 9.0)
		batch.add_line(Vector2(-90.0, 3.0), Vector2(64.0, 3.0), Color(1.0, 0.96, 0.8, 0.9), 2.4)
	elif _player.is_on_floor():
		batch.add(OrganicShape.ellipse(Vector2(0.0, 1.0), Vector2(20.0, 4.0)), Color(0.02, 0.02, 0.08, 0.35))
	batch.draw_on(self)


## A streak of light along the way the hero came.
func _add_trail(batch: PolygonBatch) -> void:
	for index: int in range(1, _trail.size()):
		var from: Vector2 = _trail[index - 1] - _player.position + BODY
		var to: Vector2 = _trail[index] - _player.position + BODY
		var fade: float = 1.0 - float(index) / TRAIL_POINTS
		batch.add_line(from, to, Color(WorldLight.GOLD, fade * 0.28), 46.0 * (0.35 + 0.65 * fade))
		batch.add_line(from, to, Color(1.0, 0.95, 0.78, fade * 0.7), 9.0 * (0.3 + 0.7 * fade))


func _leave_trail() -> void:
	if not _player.perks.is_rushing():
		_trail.clear()
	elif _trail.is_empty() or _trail[0].distance_to(_player.position) >= TRAIL_SPACING:
		_trail.insert(0, _player.position)
		if _trail.size() > TRAIL_POINTS:
			_trail.resize(TRAIL_POINTS)


## A hit that was survived: the hero flinches, and a pale light flickers over the body while nothing can hurt it.
func _show_recovery() -> void:
	var left: float = _player.perks.recovery_time
	if left > _recovery + 0.2:
		_rig.animator.flinch()
	_recovery = left
	_hero.modulate.a = 1.0
	_cover(Color(1.0, 0.95, 0.86, 0.34 * (0.5 + 0.5 * sin(_time * 21.0))) if left > 0.0 else Color.TRANSPARENT)


func _change_hero() -> void:
	if _player.hero != null:
		_rig = HeroRig.new(_player.hero)


func _show_air() -> void:
	(_hero.material as ShaderMaterial).set_shader_parameter(&"air", Color(_player.air.lerp(Color.WHITE, 0.45), AIR_SHARE))


func _cover(color: Color) -> void:
	(_hero.material as ShaderMaterial).set_shader_parameter(&"cover", color)


## The hero goes where somebody else wants.
func _show_prey(delta: float) -> void:
	var prey: Prey = _player.prey
	_player.z_index = prey.layer
	_rig.animator.struggle(prey.struggle, delta)
	_rig.update()
	var grown: Vector2 = prey.stretch * SIZE * _size * Vector2(_facing, 1.0)
	_hero.transform = Transform2D(prey.turn, grown, 0.0, prey.at - _player.position) * Transform2D(0.0, -BODY / SIZE)
	_hero.modulate.a = prey.alpha
	_cover(prey.color)
	_hero.queue_redraw()


func _on_spawned() -> void:
	modulate = Color.WHITE
	_hero.skew = 0.0
	_cover(Color.TRANSPARENT)
	_tumble = 0.0
	_facing = 1.0
	_trail.clear()
	_wisp.feet = _player.global_position
	_wisp.facing = 1.0
	_wisp.settle()
	_recovery = 0.0
	_restart_tween().kill()
	scale = Vector2.ONE
	if _rig != null:
		_rig.animator.get_up()


func _on_state_changed(state: PlayerStateMachine.State) -> void:
	_state = state
	# Jumps and landings are in the pose now. Nothing swells or shrinks.
	if state == PlayerStateMachine.State.DEAD:
		queue_redraw()
		_restart_tween().kill()
		scale = Vector2.ONE
		if _player.prey == null:
			# No scene shows what happened: the figure fades, it does not burst.
			_restart_tween().tween_property(self, ^"modulate:a", 0.0, FADE_TIME)


func _restart_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween
