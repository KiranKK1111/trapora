@abstract
class_name CatchScene
extends Node2D
## How something gets hold of the hero, from the first touch to the end.
##
## Only for the eye: the attempt is already lost, and a jump starts the next one at any time.

const SOFT: Texture2D = Sculpture.SOFT
## In front of the hero, and between the hero and the level.
const FRONT: int = 4
const BACK: int = 2

var prey: Prey
var time: float = 0.0
## Seconds until the hero is gone.
var length: float = 1.0

## The enormous ones are seen best with the camera on them.
var _aside := Vector2.ZERO
## Who did it, or null for thorns that are part of the level.
var _view: PieceView
var _theme: WorldTheme
var _start: Vector2
var _heard: Dictionary[String, bool] = {}
var _back := Node2D.new()


func setup(p_prey: Prey, view: PieceView, theme: WorldTheme) -> void:
	prey = p_prey
	_view = view
	_theme = theme
	_start = prey.at
	z_index = FRONT
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Branches, tongues and dust belong to the level: the lantern lights them, and the dusk dims them.
	material = WorldLight.get_paint()
	_back.use_parent_material = true
	_back.z_as_relative = false
	_back.z_index = BACK
	_back.texture_filter = texture_filter
	_back.draw.connect(_draw_back)
	add_child(_back)
	_begin()


func advance(delta: float) -> void:
	time += delta
	_act(delta)
	queue_redraw()
	_back.queue_redraw()


## What the camera should look at.
func get_focus() -> Vector2:
	return prey.at + _aside


func is_over() -> bool:
	return time >= length


@abstract func _begin() -> void


@abstract func _act(delta: float) -> void


## Lets whoever catches report what can be heard, once, when its [param moment] has come.
func report(event: StringName, moment: float) -> void:
	_say(event, moment)


## Air that rises from somebody under water, for whoever catches there.
func draw_air(at: Vector2, since: float, count: int = 12) -> void:
	_draw_air(at, since, count)


## Draw on [member _back] what lies behind the hero.
func _draw_back() -> void:
	pass


## From 0 to 1 between two moments.
func _part(from: float, to: float) -> float:
	return smoothstep(from, to, time)


## Reports something once, when its moment has come.
func _say(event: StringName, moment: float) -> void:
	var key: String = "%s%.2f" % [event, moment]
	if time >= moment and not _heard.has(key):
		_heard[key] = true
		prey.events.append(event)


## The side on which the hero is, seen from whoever did it.
func _get_side() -> float:
	if _view == null:
		return -1.0
	return 1.0 if _start.x >= _view.model.rect.get_center().x else -1.0


func _soft(canvas: CanvasItem, at: Vector2, half: Vector2, tint: Color) -> void:
	canvas.draw_texture_rect(SOFT, Rect2(at - half, half * 2.0), false, tint)


## Dust, steam or bubbles that leave [param at] in all directions.
func _draw_cloud(at: Vector2, since: float, count: int, reach: Vector2, size: float, tint: Color) -> void:
	var age: float = time - since
	if age <= 0.0 or age > 1.0:
		return
	for index: int in count:
		var way := Vector2.from_angle(index * 2.4) * (0.45 + 0.55 * fposmod(index * 0.618, 1.0))
		var away: Vector2 = way * reach * (1.0 - exp(-age * 5.0))
		_soft(self, at + away - Vector2(0.0, 34.0 * age * age), Vector2.ONE * size * (0.6 + age * 1.6) * (0.7 + 0.5 * fposmod(index * 0.37, 1.0)), Color(tint, tint.a * (1.0 - age) * (1.0 - age)))


## Air that rises from somebody under water.
func _draw_air(at: Vector2, since: float, count: int = 12) -> void:
	for index: int in count:
		var age: float = time - since - index * 0.06
		if age <= 0.0 or age > 1.1:
			continue
		var spot: Vector2 = at + Vector2(sin(index * 2.4) * 26.0 + sin(time * 7.0 + index) * 5.0, cos(index * 5.1) * 14.0 - 210.0 * age)
		var size: float = 2.5 + index % 4 * 1.6
		draw_circle(spot, size, Color(0.8, 0.95, 1.0, 0.22 * (1.1 - age)))
		draw_arc(spot, size, 0.0, TAU, 14, Color(0.92, 1.0, 1.0, 0.75 * (1.1 - age)), 1.2, true)
		draw_circle(spot + Vector2(-0.35, -0.4) * size, size * 0.24, Color(1.0, 1.0, 1.0, 0.9 * (1.1 - age)))
