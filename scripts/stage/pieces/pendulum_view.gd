class_name PendulumView
extends PictureView
## A spiked log on two vines.

## The spikes reach 0.45 of this from the middle. [constant PendulumModel.REACH] follows it.
const HEIGHT: float = 104.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"log", SpriteBatch.create_paint({&"play": 1.0, &"wood": Color("a07a52").lerp(theme.body_top, 0.25), &"leaf": theme.cover,
			&"accent": Color("b8b2aa").lerp(theme.thorn_tip, 0.08), &"glow": 0.0, &"shade": Color(theme.body_bottom, 0.4)}))
	add_child(Vines.new(self))


func _draw() -> void:
	_draw_cell(0, model.rect.size * 0.5, HEIGHT, Vector2.ONE, -(model as PendulumModel).get_angle(), Color(0.0, 1.0, 0.0, 1.0))


func sync(delta: float) -> void:
	super(delta)
	(get_child(0) as Node2D).queue_redraw()


## The vines need plain colours, so they are a node of their own.
class Vines extends Node2D:
	var _view: PendulumView

	func _init(view: PendulumView) -> void:
		_view = view
		show_behind_parent = true

	func _draw() -> void:
		var log: PendulumModel = _view.model
		var center: Vector2 = log.rect.size * 0.5
		var pivot: Vector2 = log.get_pivot() - log.rect.position
		var batch := PolygonBatch.new()
		# Two ropes, twisted.
		for side: float in [-1.0, 1.0]:
			var line := PackedVector2Array()
			for step: int in 9:
				var share: float = step / 8.0
				line.append(pivot.lerp(center, share) + Vector2(side * (4.0 + 9.0 * sin(share * PI)), 0.0))
			batch.add_polyline(line, Color("3a2a1a"), 7.5)
			batch.add_polyline(line, Color("a8875a"), 5.0)
			var way: Vector2 = (line[8] - line[0]).normalized()
			var length: float = line[0].distance_to(line[8])
			for twist: int in int(length / 9.0):
				var at: Vector2 = pivot.lerp(center, (twist + 0.5) * 9.0 / length)
				at += Vector2(side * (4.0 + 9.0 * sin((twist + 0.5) * 9.0 / length * PI)), 0.0)
				batch.add_line(at - way * 3.5 + way.orthogonal() * 2.4, at + way * 3.5 - way.orthogonal() * 2.4, Color("5e4428"), 1.6)
		batch.add(OrganicShape.ellipse(pivot, Vector2(16.0, 12.0), 0.0, 14), Color("3a2a1c"))
		batch.draw_on(self)
