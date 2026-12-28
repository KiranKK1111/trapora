class_name ScreenTransition
extends CanvasLayer
## Closes and opens a circle over the picture to hide a change of level.

const TIME: float = 0.28
const BLINK_TIME: float = 0.45
## A message appears only if the picture stays covered for longer than this.
const PATIENCE: float = 0.7

var _radius: float = 0.0
var _tween: Tween
var _covered_for: float = 0.0

@onready var _cover: ColorRect = %Cover
@onready var _message: Label = %Message


func _ready() -> void:
	_cover.hide()


func _process(delta: float) -> void:
	_covered_for = _covered_for + delta if _cover.visible and _radius <= 0.0 else 0.0
	_message.visible = _covered_for > PATIENCE


## Hides the picture, closing towards [param center] in viewport coordinates.
func cover(center: Vector2) -> void:
	await _animate(center, _radius if _cover.visible else _get_open_radius(), 0.0, Tween.EASE_IN)


func reveal(center: Vector2, time: float = TIME) -> void:
	await _animate(center, 0.0, _get_open_radius(), Tween.EASE_OUT, time)
	_cover.hide()


## After a new try: the dark stands close around [param center] for a moment and draws back, like a light that
## comes on again. The middle is clear from the first moment, so nobody waits for it.
func blink(center: Vector2) -> void:
	await _animate(center, _get_open_radius() * 0.3, _get_open_radius() * 1.6, Tween.EASE_OUT, BLINK_TIME)
	_cover.hide()


## Hides the picture at once.
func close() -> void:
	_cover.show()
	_set_radius(0.0)


func _animate(center: Vector2, from: float, to: float, easing: Tween.EaseType, time: float = TIME) -> void:
	if _tween != null:
		_tween.kill()
	_cover.show()
	var paint: ShaderMaterial = _cover.material
	paint.set_shader_parameter(&"center_px", center)
	paint.set_shader_parameter(&"size_px", _cover.size)
	_set_radius(from)
	_tween = create_tween()
	_tween.tween_method(_set_radius, from, to, time).set_trans(Tween.TRANS_QUAD).set_ease(easing)
	await _tween.finished


func _set_radius(radius: float) -> void:
	_radius = radius
	var paint: ShaderMaterial = _cover.material
	paint.set_shader_parameter(&"radius_px", _radius)


func _get_open_radius() -> float:
	return _cover.size.length()
