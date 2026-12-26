class_name DraftView
extends PieceView
## Wind as light streaks in its direction, or dizzy mist with turning spirals.


func _draw() -> void:
	var draft: DraftModel = model
	var batch := PolygonBatch.new()
	if draft.is_mirror():
		_add_mist(batch, draft.strength)
	else:
		_add_streaks(batch, draft.strength)
	batch.draw_on(self)


func _add_mist(batch: PolygonBatch, strength: float) -> void:
	var size: Vector2 = model.rect.size
	var count: int = ceili(size.x / 70.0)
	for index: int in count:
		var at := Vector2((index + 0.5) * size.x / count, size.y * (0.55 + 0.25 * sin(index * 2.3)) + 8.0 * sin(_time * 1.3 + index))
		var color := Color("c49aff") if index % 2 == 0 else Color("ff9ae0")
		batch.add(OrganicShape.ellipse(at, Vector2(74.0, 58.0), 0.0, 18), Color(color, 0.1 + 0.06 * strength))
		batch.add(OrganicShape.ellipse(at, Vector2(50.0, 40.0), 0.0, 18), Color(color, 0.1 + 0.06 * strength))
		if index % 2 == 0:
			_add_spiral(batch, at, 22.0 + 5.0 * strength, Color(1.0, 0.95, 1.0, 0.45 + 0.4 * strength), index)


func _add_spiral(batch: PolygonBatch, at: Vector2, radius: float, color: Color, index: int) -> void:
	var line := PackedVector2Array()
	for point: int in 15:
		var share: float = point / 14.0
		line.append(at + Vector2.from_angle(share * TAU * 1.6 - _time * 3.0 + index) * radius * share)
	batch.add_polyline(line, color, 3.6)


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
