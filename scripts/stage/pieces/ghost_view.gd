class_name GhostView
extends PieceView
## An old shroud with two lights in the dark of its hood. It covers its face when somebody looks.

const UNIT: float = 34.0

var _shame: float = 0.0
var _way: float = -1.0
var _fade: float = 1.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	add_child(_create_glow(GhostModel.SIZE * 0.5, 230.0, Color("8fb0ff"), 0.4))


func sync(delta: float) -> void:
	var ghost: GhostModel = model
	var moved: float = ghost.rect.position.x - position.x
	if absf(moved) > 0.1:
		_way = signf(moved)
	_shame = move_toward(_shame, 1.0 if ghost.is_shy or not ghost.is_awake else 0.0, delta * 6.0)
	_fade = move_toward(_fade, 0.0 if ghost.is_gone else 1.0, delta * 3.0)
	modulate.a = _fade * (0.94 - 0.3 * _shame)
	super(delta)


func _draw() -> void:
	var middle: Vector2 = GhostModel.SIZE * 0.5 + Vector2(0.0, 4.0 * sin(_time * 2.8))
	var cell: int = 3 if _shame > 0.5 else [0, 1, 2, 1][int(_time * 5.0) % 4]
	Sculpture.draw(self, &"ghost", cell, Transform2D(_way * 0.12 * (1.0 - _shame), Vector2(_way, 1.0), 0.0, middle), UNIT)
