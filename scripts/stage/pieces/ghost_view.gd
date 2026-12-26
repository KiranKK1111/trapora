class_name GhostView
extends PieceView
## White, round and embarrassed. It covers its eyes when somebody looks.

const EDGE := Color("2c2452")
const BODY := Color("f2f0ff")

var _shame: float = 0.0
var _way: float = -1.0
var _fade: float = 1.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	add_child(_create_glow(GhostModel.SIZE * 0.5, 260.0, Color("a8b8ff"), 0.45))


func sync(delta: float) -> void:
	var ghost: GhostModel = model
	var moved: float = ghost.rect.position.x - position.x
	if absf(moved) > 0.1:
		_way = signf(moved)
	_shame = move_toward(_shame, 1.0 if ghost.is_shy or not ghost.is_awake else 0.0, delta * 6.0)
	_fade = move_toward(_fade, 0.0 if ghost.is_gone else 1.0, delta * 3.0)
	modulate.a = _fade * (1.0 - 0.35 * _shame)
	super(delta)


func _draw() -> void:
	var middle: Vector2 = GhostModel.SIZE * 0.5 + Vector2(0.0, 4.0 * sin(_time * 2.8))
	var batch := PolygonBatch.new()
	batch.transform = Transform2D(_way * 0.1 * (1.0 - _shame), middle)
	for layer: Vector2 in [Vector2(3.5, 0.0), Vector2(0.0, 1.0)]:
		var color: Color = EDGE if layer.y == 0.0 else BODY
		batch.add(OrganicShape.ellipse(Vector2(0.0, -5.0), Vector2(29.0, 28.0) + Vector2.ONE * layer.x, 0.0, 30), color)
		batch.add(PackedVector2Array([Vector2(-29.0 - layer.x, -5.0), Vector2(29.0 + layer.x, -5.0), Vector2(26.0 + layer.x, 21.0), Vector2(-26.0 - layer.x, 21.0)]), color)
		for index: int in 4:
			batch.add(OrganicShape.ellipse(Vector2((index - 1.5) * 14.0, 20.0 + 2.5 * sin(_time * 5.0 + index * 1.6)), Vector2(8.2, 9.0) + Vector2.ONE * layer.x, 0.0, 14), color)
	batch.add(OrganicShape.ellipse(Vector2(-_way * 11.0, -6.0), Vector2(15.0, 21.0), 0.0, 20), Color("d5d4f6"))
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(_way * 7.0 + side * 9.0, -9.0)
		batch.add(OrganicShape.ellipse(eye, Vector2(5.0, 7.5), 0.0, 14), EDGE)
		batch.add(OrganicShape.ellipse(eye + Vector2(1.5, -2.5), Vector2(1.8, 2.2), 0.0, 8), Color.WHITE)
		batch.add(OrganicShape.ellipse(eye + Vector2(side * 4.0, 11.0), Vector2(5.0, 3.0), 0.0, 10), Color(1.0, 0.55, 0.7, 0.4 + 0.5 * _shame))
	batch.add(OrganicShape.ellipse(Vector2(_way * 7.0, 7.0), Vector2(6.0, 3.0 + 7.0 * (1.0 - _shame)), 0.0, 14), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(_way * 7.0, 11.0), Vector2(3.6, 3.4 * (1.0 - _shame)), 0.0, 10), Color("ff7d9d"))
	# Small hands: in front of the eyes, or raised to say hello.
	for side: float in [-1.0, 1.0]:
		var raised := Vector2(side * 33.0, -14.0 + 4.0 * sin(_time * 9.0 + side))
		var hand: Vector2 = raised.lerp(Vector2(_way * 7.0 + side * 9.0, -7.0), _shame)
		batch.add(OrganicShape.ellipse(hand, Vector2(10.5, 9.5), 0.0, 16), EDGE)
		batch.add(OrganicShape.ellipse(hand, Vector2(7.8, 6.8), 0.0, 16), BODY)
	batch.draw_on(self)
