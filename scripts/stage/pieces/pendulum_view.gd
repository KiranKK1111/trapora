class_name PendulumView
extends PictureView
## A spiked log on two vines.

const HEIGHT: float = 104.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"log", SpriteBatch.create_paint({&"wood": Color("a07a52").lerp(theme.body_top, 0.25), &"leaf": theme.cover,
			&"accent": theme.thorn_tip.lerp(Color.WHITE, 0.25), &"glow": 0.4, &"shade": Color(theme.body_bottom, 0.4)}))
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
		for side: float in [-1.0, 1.0]:
			var line := PackedVector2Array()
			for step: int in 9:
				var share: float = step / 8.0
				line.append(pivot.lerp(center, share) + Vector2(side * (4.0 + 9.0 * sin(share * PI)), 0.0))
			batch.add_polyline(line, Color("3f5a2c"), 7.0)
			batch.add_polyline(line, Color("7f9a4a"), 3.0)
			for leaf: int in range(1, 8):
				batch.add(OrganicShape.ellipse(line[leaf] + Vector2(side * 9.0, 2.0), Vector2(10.0, 5.0), side * 0.6, 10), Color("5f8a3a"))
		batch.add(OrganicShape.ellipse(pivot, Vector2(16.0, 12.0), 0.0, 14), Color("4a3626"))
		batch.draw_on(self)
