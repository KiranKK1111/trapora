class_name SpeechBubbles
extends Node2D
## Short remarks in bubbles: one for whoever is teasing the player, and one above the hero's head.

const STAY: float = 1.25
const LONG_STAY: float = 1.9
const FADE: float = 0.18
const FONT_SIZE: int = 32
const PADDING := Vector2(22.0, 12.0)
const PAPER := Color("fffaf0")
const THOUGHT_PAPER := Color("e8f0ff")
const INK := Color("35234a")
const TAIL: float = 18.0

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
	var grown: float = minf(bubble.age / FADE, 1.0)
	var alpha: float = clampf((bubble.stay + FADE - bubble.age) / FADE, 0.0, 1.0)
	var size: Vector2 = font.get_string_size(bubble.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE) + PADDING * 2.0
	draw_set_transform(bubble.at, 0.0, Vector2.ONE * (grown + 0.28 * sin(grown * PI)))
	var box := Rect2(Vector2(-size.x * 0.5, -size.y - TAIL), size)
	var paper: Color = THOUGHT_PAPER if is_thought else PAPER
	for layer: int in 2:
		var color := Color(INK if layer == 0 else paper, alpha)
		var extra: float = 4.0 if layer == 0 else 0.0
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(roundi(size.y * 0.5))
		draw_style_box(style, box.grow(extra))
		if is_thought:
			draw_circle(Vector2(-8.0, -8.0), 7.0 + extra, color, true, -1.0, true)
			draw_circle(Vector2(0.0, 6.0), 4.0 + extra, color, true, -1.0, true)
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(-13.0 - extra, -TAIL - 2.0), Vector2(13.0 + extra, -TAIL - 2.0), Vector2(0.0, extra * 1.6)]), color)
	draw_string(font, box.position + Vector2(PADDING.x, PADDING.y + font.get_ascent(FONT_SIZE)), bubble.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, Color(INK, alpha))
