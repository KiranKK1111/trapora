class_name JesterView
extends PieceView
## The Trickster. Three of him bow at the same time, but only one of them casts a shadow.

const UNIT: float = 45.0
const RED := Color("a8142c")
const CARD := Color("f1e9da")


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 1


func _draw() -> void:
	var jester: JesterModel = model
	if jester.state == JesterModel.State.AWAY:
		return
	match jester.state:
		JesterModel.State.ARRIVING, JesterModel.State.HIDING:
			if jester.state == JesterModel.State.ARRIVING:
				_draw_figure(_get_foot(model.rect), minf(jester.time * 3.0, 1.0))
			for index: int in JesterModel.PLACES.size():
				if jester.state == JesterModel.State.HIDING or index == 1:
					_draw_smoke(_get_foot(jester.get_place(index)), jester.time)
		JesterModel.State.SHOWING:
			for index: int in JesterModel.PLACES.size():
				if jester.burst[index]:
					continue
				var foot: Vector2 = _get_foot(jester.get_place(index))
				if index == jester.real:
					# The only honest thing about him.
					Sculpture.draw_shadow(self, foot, 50.0, 1.3)
				_draw_figure(foot, minf(jester.time * 5.0, 1.0))
				_draw_smoke(foot, 0.25 + jester.time)
		JesterModel.State.HURT, JesterModel.State.BEATEN:
			var share: float = minf(jester.time / (RulerModel.FAREWELL_TIME if jester.is_beaten() else RulerModel.HURT_TIME), 1.0)
			var foot: Vector2 = _get_foot(model.rect) - Vector2(0.0, 230.0 * share if jester.is_beaten() else 0.0)
			var spin := Transform2D(share * (12.0 if jester.is_beaten() else 0.0), Vector2.ONE * maxf(1.0 - share * share, 0.01), 0.0, foot - Vector2(0.0, 50.0))
			Sculpture.draw(self, &"jester", 1, spin * Transform2D(0.0, Vector2(0.0, 50.0)), UNIT)
	var batch := PolygonBatch.new()
	if not jester.is_beaten():
		var place: Vector2 = _get_foot(jester.get_place(1))
		RulerPainter.add_health(batch, Vector2(place.x, place.y - 400.0), jester.health)
	for card: JesterModel.Card in jester.cards:
		_add_card(batch, jester, card)
	batch.draw_on(self)


func _get_foot(area: Rect2) -> Vector2:
	return Vector2(area.get_center().x, area.end.y) - position


func _draw_smoke(foot: Vector2, time: float) -> void:
	if time > 0.7:
		return
	var share: float = time / 0.7
	for index: int in 14:
		var way := Vector2.from_angle(index * 2.399)
		var size: float = 90.0 + 60.0 * share
		var at: Vector2 = foot + Vector2(0.0, -56.0 - 26.0 * share) + way * Vector2(40.0, 54.0) * (0.4 + share)
		draw_texture_rect(Sculpture.SOFT, Rect2(at - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(Color("8a76b8") if index % 2 == 0 else Color("d8cfe8"), 0.75 * (1.0 - share)))


## [param shown] is how much of him is there, from 0 to 1.
func _draw_figure(foot: Vector2, shown: float) -> void:
	if shown > 0.01:
		Sculpture.draw(self, &"jester", 0, Transform2D(sin(_time * 3.4) * 0.05, Vector2(1.0, 1.0 + 0.012 * sin(_time * 5.0)) * shown, 0.0, foot), UNIT)


func _add_card(batch: PolygonBatch, jester: JesterModel, card: JesterModel.Card) -> void:
	var area: Rect2 = jester.get_card_area(card)
	area.position -= position
	var floor_y: float = Playfield.FLOOR_ROW * Playfield.CELL - position.y
	if card.age < JesterModel.CARD_AIM + JesterModel.CARD_FALL:
		var share: float = minf(card.age / JesterModel.CARD_AIM, 1.0)
		batch.add(OrganicShape.ellipse(Vector2(area.get_center().x, floor_y), Vector2(14.0 + 20.0 * share, 7.0), 0.0, 20), Color(1.0, 0.2, 0.3, 0.25 + 0.4 * share))
	if card.age <= JesterModel.CARD_AIM:
		return
	batch.transform = Transform2D(0.08 * sin(card.age * 30.0), area.get_center())
	var half: Vector2 = area.size * 0.5
	var paper := PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
	batch.add(Transform2D(0.0, Vector2(3.0, 5.0)) * paper, Color(0.0, 0.0, 0.05, 0.35))
	batch.add_shape(paper, OrganicShape.vertical_gradient(paper, CARD.lightened(0.4), CARD.darkened(0.16), -half.y, half.y))
	batch.add(PackedVector2Array([Vector2(0.0, -19.0), Vector2(13.0, 0.0), Vector2(0.0, 19.0), Vector2(-13.0, 0.0)]), RED)
	batch.add(PackedVector2Array([Vector2(0.0, -19.0), Vector2(0.0, 19.0), Vector2(-13.0, 0.0)]), RED.lightened(0.14))
	batch.transform = Transform2D.IDENTITY
