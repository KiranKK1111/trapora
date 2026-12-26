class_name PointPopups
extends Node2D
## Numbers that rise from the place where points were earned.

const LIFE: float = 0.95
const RISE: float = 78.0
const COPIES: int = 10
const COLOR := Color("fff1c4")
const COMBO_COLOR := Color("ff9d5c")

@export var font: Font

var _labels: Array[Label] = []
var _next: int = 0


func show_points(points: int, combo: int, at: Vector2) -> void:
	var text: String = "+%d" % points
	if combo > 1:
		text += "  x%d!" % combo
	show_text(text, at, COMBO_COLOR if combo > 1 else COLOR, 1.0 + 0.12 * maxi(combo - 1, 0))


func show_text(text: String, at: Vector2, color: Color = COLOR, size: float = 1.0) -> void:
	var label: Label = _take_label()
	label.text = text
	label.modulate = color
	label.reset_size()
	label.pivot_offset = label.size * 0.5
	label.position = at - label.size * 0.5 - Vector2(0.0, 34.0)
	label.scale = Vector2.ONE * 0.4
	label.show()
	var tween: Tween = label.create_tween().set_parallel()
	label.set_meta(&"tween", tween)
	tween.tween_property(label, ^"scale", Vector2.ONE * size, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, ^"position:y", label.position.y - RISE, LIFE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, ^"modulate:a", 0.0, LIFE * 0.35).set_delay(LIFE * 0.65)
	tween.chain().tween_callback(label.hide)


func _take_label() -> Label:
	if _labels.size() < COPIES:
		var label := Label.new()
		label.add_theme_font_override(&"font", font)
		label.add_theme_font_size_override(&"font_size", 40)
		label.add_theme_color_override(&"font_outline_color", Color("2a1d3d"))
		label.add_theme_constant_override(&"outline_size", 12)
		label.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(label)
		_labels.append(label)
		return label
	_next = (_next + 1) % COPIES
	(_labels[_next].get_meta(&"tween") as Tween).kill()
	return _labels[_next]
