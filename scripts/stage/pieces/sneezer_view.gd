class_name SneezerView
extends PieceView
## A furry round creature with a large nose, a scarf and a cold.

const UNIT: float = 50.0


func _draw() -> void:
	var sneezer: SneezerModel = model
	var side: float = signf(model.spec.travel.x)
	var breath: float = 0.0
	var blast: float = 0.0
	match sneezer.state:
		SneezerModel.State.INHALING:
			breath = smoothstep(0.0, 1.0, sneezer.time / SneezerModel.INHALE_TIME)
		SneezerModel.State.SNEEZING:
			blast = 1.0
		SneezerModel.State.RESTING:
			blast = maxf(0.0, 1.0 - sneezer.time * 3.0)
	var tremble: float = sin(_time * 70.0) * 2.2 * breath
	var idle: float = 0.015 * sin(_time * 3.0)
	var stretch := Vector2(1.0 + 0.1 * breath + 0.14 * blast - idle, 1.0 + 0.14 * breath - 0.17 * blast + idle)
	var foot := Vector2(model.rect.size.x * 0.5 + tremble, model.rect.size.y)
	var lean: float = side * (-0.14 * breath + 0.2 * blast)
	var cell: int = 0
	if blast > 0.3:
		cell = 3
	elif breath > 0.0:
		cell = 2 if breath > 0.7 else 1
	Sculpture.draw_shadow(self, Vector2(foot.x, foot.y + 1.0), 56.0)
	Sculpture.draw(self, &"fluff", cell, Transform2D(lean, stretch * Vector2(side, 1.0), 0.0, foot), UNIT, _get_light())
	if blast > 0.0:
		_draw_blast(foot + Vector2(side * 62.0, -46.0), side, sneezer.is_hiccup(), sneezer.time if sneezer.state == SneezerModel.State.SNEEZING else 0.14 + sneezer.time)
	elif breath > 0.0:
		_draw_draught(foot + Vector2(side * 54.0, -48.0), side, breath)


## Air that is drawn in.
func _draw_draught(at: Vector2, side: float, breath: float) -> void:
	var batch := PolygonBatch.new()
	for index: int in 9:
		var share: float = fposmod(-_time * 1.9 + index * 0.31, 1.0)
		var from: Vector2 = at + Vector2(side * share * 190.0, (index - 4.0) * 17.0 * (0.25 + share))
		var way: Vector2 = (from - at).normalized() * 30.0
		batch.add(OrganicShape.tapered(from, from + way * 0.5, from + way, 3.0, 0.6, 4), Color(1.0, 1.0, 1.0, 0.4 * breath * sin(share * PI)))
	batch.draw_on(self)


## A cloud of fine drops.
func _draw_blast(at: Vector2, side: float, is_upward: bool, age: float) -> void:
	var fade: float = clampf(1.0 - age * 2.2, 0.0, 1.0)
	var way := Vector2(side * 0.35, -1.0).normalized() if is_upward else Vector2(side, -0.22).normalized()
	for index: int in 34:
		var spread: float = (index * 7 % 34 / 33.0 - 0.5) * 1.1
		var distance: float = (60.0 + 45.0 * (index % 5)) * (0.35 + age * 4.0)
		var to: Vector2 = at + way.rotated(spread) * distance
		var size: float = 26.0 + 16.0 * (index % 4) + 60.0 * age if index % 3 != 0 else 9.0
		draw_texture_rect(Sculpture.SOFT, Rect2(to - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(0.88, 0.96, 1.0, (0.4 if index % 3 != 0 else 0.95) * fade))
