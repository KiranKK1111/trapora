class_name DraftView
extends PieceView
## Wind as light streaks in its direction, or mist that turns left and right around.


func _draw() -> void:
	var draft: DraftModel = model
	var batch := PolygonBatch.new()
	if draft.is_mirror():
		_draw_mist(draft.strength)
	else:
		_add_streaks(batch, draft.strength)
	batch.draw_on(self)


## Thick mist that glitters like broken glass. The splinters drift towards each other.
func _draw_mist(strength: float) -> void:
	var size: Vector2 = model.rect.size
	var count: int = ceili(size.x / 42.0)
	for index: int in count:
		var way: float = 1.0 if index % 2 == 0 else -1.0
		var at := Vector2((index + 0.5) * size.x / count + way * 26.0 * sin(_time * 0.7 + index), size.y * (0.62 + 0.26 * sin(index * 2.3)) + 9.0 * sin(_time * 1.1 + index * 1.3))
		var color := Color("9a78d8") if index % 2 == 0 else Color("d88ad0")
		_draw_soft(at, Vector2(120.0, 82.0 + 24.0 * sin(index * 1.9)), Color(color, 0.3 + 0.2 * strength))
	for index: int in count * 2:
		var way: float = 1.0 if index % 2 == 0 else -1.0
		var at := Vector2(fposmod(index * 97.0 + way * _time * (46.0 + index % 5 * 9.0), size.x), size.y * (0.15 + 0.8 * fposmod(index * 0.618, 1.0)))
		var blink: float = pow(absf(sin(_time * 2.3 + index * 1.7)), 6.0) * sin(PI * at.x / size.x)
		_draw_soft(at, Vector2.ONE * 9.0, Color(1.0, 0.95, 1.0, blink * (0.5 + 0.5 * strength)))
		draw_line(at - Vector2(7.0, 0.0) * blink, at + Vector2(7.0, 0.0) * blink, Color(1.0, 1.0, 1.0, blink), 1.4, true)


func _add_streaks(batch: PolygonBatch, strength: float) -> void:
	var size: Vector2 = model.rect.size
	var way := Vector2(model.spec.travel).normalized()
	var length: float = absf(way.x) * size.x + absf(way.y) * size.y
	var breadth: float = absf(way.y) * size.x + absf(way.x) * size.y
	var count: int = ceili(breadth / 26.0)
	var origin := Vector2(size.x if way.x < 0.0 else 0.0, size.y if way.y < 0.0 else 0.0)
	for index: int in count:
		var pace: float = 0.5 + 0.2 * (index * 7 % 5)
		var share: float = fposmod(_time * pace + index * 0.37, 1.0)
		var across: Vector2 = Vector2(absf(way.y), absf(way.x)) * (index + 0.5) * breadth / count
		var from: Vector2 = origin + across + way * length * share
		var faded: float = sin(share * PI) * (0.4 + 0.5 * strength)
		batch.add(OrganicShape.tapered(from, from + way * 30.0 + way.orthogonal() * 6.0, from + way * 62.0, 1.0, 4.6, 5), Color(1.0, 1.0, 1.0, faded))
