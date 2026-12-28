class_name SpeechBubbles
extends Node2D
## Short remarks on small dark plates: one for whoever is teasing the player, and one above the hero's head.

const STAY: float = 1.25
const LONG_STAY: float = 1.9
const FADE: float = 0.18
const FONT_SIZE: int = 25
const PADDING := Vector2(16.0, 9.0)
## A dark plate with a line of light below it. It stays out of the way of the picture.
const PLATE := Color(0.03, 0.035, 0.06, 0.72)
const LINE := Color(1.0, 0.86, 0.6, 0.8)
const INK := Color(0.97, 0.94, 0.87)
const TAIL: float = 16.0

@export var font: Font

## One remark at a time for each speaker: 0 is a piece, 1 the hero.
class Bubble:
	extends RefCounted
	var text: String
	var at: Vector2
	var age: float = -1.0
	var stay: float = STAY

## Where the hero's bubble hangs.
var hero_at: Vector2

var _bubbles: Array[Bubble] = [Bubble.new(), Bubble.new()]


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func say(text: String, at: Vector2) -> void:
	_show(_bubbles[0], text, at, STAY)


func think(text: String) -> void:
	_show(_bubbles[1], text, hero_at, LONG_STAY)


func clear() -> void:
	for bubble: Bubble in _bubbles:
		bubble.age = -1.0
	queue_redraw()


func is_silent() -> bool:
	return _bubbles[0].age < 0.0


func get_text(speaker: int) -> String:
	return _bubbles[speaker].text if _bubbles[speaker].age >= 0.0 else ""


func _show(bubble: Bubble, text: String, at: Vector2, stay: float) -> void:
	bubble.text = text
	bubble.at = at
	bubble.age = 0.0
	bubble.stay = stay
	queue_redraw()


func _process(delta: float) -> void:
	_bubbles[1].at = hero_at
	for bubble: Bubble in _bubbles:
		if bubble.age >= 0.0:
			bubble.age += delta
			if bubble.age > bubble.stay + FADE:
				bubble.age = -1.0
			queue_redraw()


func _draw() -> void:
	for index: int in _bubbles.size():
		if _bubbles[index].age >= 0.0:
			_draw_bubble(_bubbles[index], index == 1)


func _draw_bubble(bubble: Bubble, is_thought: bool) -> void:
	var shown: float = smoothstep(0.0, 1.0, minf(bubble.age / FADE, 1.0))
	var alpha: float = clampf((bubble.stay + FADE - bubble.age) / FADE, 0.0, 1.0) * shown
	var size: Vector2 = font.get_string_size(bubble.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE) + PADDING * 2.0
	# It rises into place and does not bounce.
	draw_set_transform(bubble.at + Vector2(0.0, 8.0 * (1.0 - shown)))
	var box := Rect2(Vector2(-size.x * 0.5, -size.y - TAIL), size)
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(PLATE, PLATE.a * alpha)
	plate.set_corner_radius_all(5)
	plate.border_color = Color(LINE, LINE.a * alpha)
	plate.border_width_bottom = 2
	draw_style_box(plate, box)
	if not is_thought:
		draw_colored_polygon(PackedVector2Array([Vector2(-7.0, -TAIL), Vector2(7.0, -TAIL), Vector2(0.0, -TAIL + 8.0)]), Color(LINE, LINE.a * alpha))
	draw_string(font, box.position + Vector2(PADDING.x, PADDING.y + font.get_ascent(FONT_SIZE)), bubble.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, Color(INK, alpha))
