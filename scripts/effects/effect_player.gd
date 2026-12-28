class_name EffectPlayer
extends Node2D
## Plays [EffectDefinition] bursts. Emitters are created on first use and then reused.

const COPIES: int = 3
const LEAN_SHARE: float = 0.5
const WARM_UP_TIME: float = 1.5
const REACH := Rect2(-400.0, -400.0, 800.0, 800.0)
const DOT: Texture2D = preload("res://resources/effects/soft_dot.tres")

## Slow devices get half of the particles of every burst.
var is_rich: bool = true:
	set(value):
		is_rich = value
		for copies: Array in _emitters.values():
			for emitter: GPUParticles2D in copies:
				emitter.amount_ratio = 1.0 if value else LEAN_SHARE

var _emitters: Dictionary[EffectDefinition, Array] = {}
var _next: Dictionary[EffectDefinition, int] = {}


## Creates the emitters ahead of time, so the first use causes no delay.
func prepare(effect: EffectDefinition) -> void:
	if _emitters.has(effect):
		return
	var copies: Array[GPUParticles2D] = []
	for index: int in COPIES:
		var emitter: GPUParticles2D = _create_emitter(effect)
		add_child(emitter)
		copies.append(emitter)
	_emitters[effect] = copies
	_next[effect] = 0


## Shows every prepared effect once, too faint to be noticed.
func warm_up(at: Vector2) -> void:
	modulate.a = 0.01
	for effect: EffectDefinition in _emitters:
		play(effect, at)
	await get_tree().create_timer(WARM_UP_TIME).timeout
	modulate.a = 1.0


func play(effect: EffectDefinition, at: Vector2) -> void:
	prepare(effect)
	var emitter: GPUParticles2D = _emitters[effect][_next[effect]]
	_next[effect] = (_next[effect] + 1) % COPIES
	emitter.position = at
	emitter.reset_physics_interpolation()
	emitter.restart()


func _create_emitter(effect: EffectDefinition) -> GPUParticles2D:
	var emitter := GPUParticles2D.new()
	emitter.emitting = false
	emitter.one_shot = true
	emitter.explosiveness = 0.95
	emitter.amount = effect.amount
	emitter.lifetime = effect.lifetime
	emitter.process_material = effect.motion
	emitter.texture = DOT
	emitter.modulate = effect.color
	emitter.visibility_rect = REACH
	emitter.amount_ratio = 1.0 if is_rich else LEAN_SHARE
	# Dust and splinters are things of the level: the lantern lights them, and the dusk dims them.
	emitter.material = WorldLight.get_paint()
	if effect.glowing:
		var additive := CanvasItemMaterial.new()
		additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		emitter.material = additive
	return emitter
