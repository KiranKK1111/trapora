class_name HeroPortrait
extends Control
## Shows a hero. Only a lively one moves.

@export var is_running: bool = false
## Height of the picture in the units of a hero. The tallest hats need 122.
@export var height: float = 102.0

var _rig: HeroRig


func show_hero(hero: HeroDefinition) -> void:
	if material == null:
		material = HeroMesh.create_paint()
	_rig = HeroRig.new(hero)
	_rig.animator.advance(0.0, 0.0, true, false, false, 0.3)
	_rig.update()
	queue_redraw()


func _process(delta: float) -> void:
	if _rig == null or not is_visible_in_tree():
		return
	_rig.animator.advance(HeroAnimator.RUN_SPEED * 0.8 if is_running else 0.0, 0.0, true, false, false, delta)
	_rig.update()
	queue_redraw()


func _draw() -> void:
	if _rig == null:
		return
	var grown: float = size.y / height
	# The shadow has no lean, so the light leaves it alone.
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.94), 0.0, Vector2.ONE * grown)
	draw_colored_polygon(OrganicShape.ellipse(Vector2.ZERO, Vector2(21.0, 3.6)), Color(0.02, 0.02, 0.08, 0.35))
	_rig.draw_on(self)
