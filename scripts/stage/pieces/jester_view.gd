class_name JesterView
extends PieceView
## The Trickster. Three of him bow at the same time, but only one of them casts a shadow.

const RED := Color("e23a5a")
const BLUE := Color("3f4fd0")
const MASK := Color("fff6ea")
const GOLD := RulerPainter.GOLD
const EDGE := RulerPainter.EDGE


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 1


func _draw() -> void:
	var jester: JesterModel = model
	if jester.state == JesterModel.State.AWAY:
		return
	var batch := PolygonBatch.new()
	match jester.state:
		JesterModel.State.ARRIVING, JesterModel.State.HIDING:
			for index: int in JesterModel.PLACES.size():
				if jester.state == JesterModel.State.HIDING or index == 1:
					_add_smoke(batch, _get_foot(jester.get_place(index)), jester.time)
			if jester.state == JesterModel.State.ARRIVING:
				_add_figure(batch, _get_foot(model.rect), jester, minf(jester.time * 3.0, 1.0), false)
		JesterModel.State.SHOWING:
			for index: int in JesterModel.PLACES.size():
				if jester.burst[index]:
					continue
				var foot: Vector2 = _get_foot(jester.get_place(index))
				if index == jester.real:
					# The only honest thing about him.
					RulerPainter.add_shadow(batch, foot.x, foot.y, 46.0, 0.0)
				_add_smoke(batch, foot, 0.25 + jester.time)
				_add_figure(batch, foot, jester, minf(jester.time * 5.0, 1.0), index != jester.real)
		JesterModel.State.HURT, JesterModel.State.BEATEN:
			var share: float = minf(jester.time / (RulerModel.FAREWELL_TIME if jester.is_beaten() else RulerModel.HURT_TIME), 1.0)
			var foot: Vector2 = _get_foot(model.rect) - Vector2(0.0, 230.0 * share if jester.is_beaten() else 0.0)
			batch.transform = Transform2D(share * (12.0 if jester.is_beaten() else 0.0), foot - Vector2(0.0, 50.0))
			_add_figure(batch, Vector2(0.0, 50.0), jester, 1.0 - share * share, false, false)
			batch.transform = Transform2D.IDENTITY
	if not jester.is_beaten():
		var place: Vector2 = _get_foot(jester.get_place(1))
		RulerPainter.add_health(batch, Vector2(place.x, place.y - 400.0), jester.health)
	for card: JesterModel.Card in jester.cards:
		_add_card(batch, jester, card)
	batch.draw_on(self)


func _get_foot(area: Rect2) -> Vector2:
	return Vector2(area.get_center().x, area.end.y) - position


func _add_smoke(batch: PolygonBatch, foot: Vector2, time: float) -> void:
	if time > 0.7:
		return
	var share: float = time / 0.7
	for index: int in 9:
		var way := Vector2.from_angle(index * 2.399)
		batch.add(OrganicShape.ellipse(foot + Vector2(0.0, -50.0) + way * Vector2(34.0, 44.0) * (0.5 + share), Vector2.ONE * 32.0 * (1.0 - share * 0.6), 0.0, 16), Color(Color("d8b8ff") if index % 2 == 0 else Color("ffd0e8"), 0.8 * (1.0 - share)))


## [param shown] is how much of him is there, from 0 to 1. A lie looks to the wrong side now and then.
func _add_figure(batch: PolygonBatch, foot: Vector2, jester: JesterModel, shown: float, is_lie: bool, is_placed: bool = true) -> void:
	if shown <= 0.01:
		return
	var sway: float = sin(_time * 3.4) * 0.05
	if is_placed:
		batch.transform = Transform2D(sway, Vector2(1.0, 1.0) * shown, 0.0, foot)
		foot = Vector2.ZERO
	for side: float in [-1.0, 1.0]:
		var color: Color = RED if side < 0.0 else BLUE
		batch.add_line(foot + Vector2(side * 9.0, -34.0), foot + Vector2(side * 12.0, -6.0), EDGE, 14.0)
		batch.add_line(foot + Vector2(side * 9.0, -34.0), foot + Vector2(side * 12.0, -7.0), color, 8.0)
		batch.add(PackedVector2Array([foot + Vector2(side * 4.0, 0.0), foot + Vector2(side * 6.0, -12.0), foot + Vector2(side * 32.0, -13.0), foot + Vector2(side * 20.0, 0.0)]), EDGE)
		batch.add(OrganicShape.ellipse(foot + Vector2(side * 32.0, -14.0), Vector2(5.0, 5.0), 0.0, 12), GOLD)
		# Arms wide open, as if nothing had ever happened.
		var hand: Vector2 = foot + Vector2(side * 38.0, -58.0 + 6.0 * sin(_time * 5.0 + side))
		batch.add_line(foot + Vector2(side * 12.0, -50.0), hand, EDGE, 13.0)
		batch.add_line(foot + Vector2(side * 12.0, -50.0), hand, color.lightened(0.1), 7.5)
		batch.add(OrganicShape.ellipse(hand, Vector2(7.5, 7.5), 0.0, 14), EDGE)
		batch.add(OrganicShape.ellipse(hand, Vector2(5.0, 5.0), 0.0, 14), Color.WHITE)
	batch.add(OrganicShape.ellipse(foot + Vector2(0.0, -42.0), Vector2(21.0, 24.0), 0.0, 22), EDGE)
	batch.add(OrganicShape.ellipse(foot + Vector2(0.0, -42.0), Vector2(17.5, 20.5), 0.0, 22), BLUE)
	batch.add(PackedVector2Array([foot + Vector2(0.0, -62.0), foot + Vector2(0.0, -22.0), foot + Vector2(-13.0, -29.0), foot + Vector2(-17.0, -44.0), foot + Vector2(-11.0, -57.0)]), RED)
	for index: int in 7:
		var x: float = (index - 3) * 7.0
		batch.add(PackedVector2Array([foot + Vector2(x - 6.0, -62.0), foot + Vector2(x, -49.0 - absf(index - 3) * 1.5), foot + Vector2(x + 6.0, -62.0)]), GOLD if index % 2 == 0 else MASK)
	var head: Vector2 = foot + Vector2(0.0, -76.0)
	# Three horns with bells.
	for index: int in 3:
		var side: float = index - 1.0
		var root: Vector2 = head + Vector2(side * 9.0, -11.0)
		var tip: Vector2 = root + Vector2(side * 35.0 + 3.0 * sin(_time * 4.0 + index), -12.0 - 20.0 * (1.0 - absf(side)))
		var bend: Vector2 = root + Vector2(side * 18.0, -32.0)
		batch.add(OrganicShape.tapered(root, bend, tip, 25.0, 8.0, 7), EDGE)
		batch.add(OrganicShape.tapered(root, bend, tip, 18.0, 4.0, 7), [RED, GOLD, BLUE][index] as Color)
		batch.add(OrganicShape.ellipse(tip, Vector2(6.0, 6.0), 0.0, 12), EDGE)
		batch.add(OrganicShape.ellipse(tip, Vector2(4.0, 4.0), 0.0, 12), GOLD)
	batch.add(OrganicShape.ellipse(head, Vector2(20.0, 21.0), 0.0, 24), EDGE)
	batch.add(OrganicShape.ellipse(head, Vector2(17.0, 18.0), 0.0, 24), MASK)
	var look: float = signf(sin(_time * 1.9)) * (-3.0 if is_lie else 3.0)
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = head + Vector2(side * 7.0, -3.0)
		if jester.is_away() and jester.state != JesterModel.State.ARRIVING:
			RulerPainter.add_cross(batch, eye, 4.5)
		else:
			batch.add(PackedVector2Array([eye + Vector2(-4.5, 0.0), eye + Vector2(0.0, -8.0), eye + Vector2(4.5, 0.0), eye + Vector2(0.0, 6.0)]), RED if side < 0.0 else BLUE)
			batch.add(OrganicShape.ellipse(eye + Vector2(look, -0.5) * 0.7, Vector2(2.6, 3.2), 0.0, 10), EDGE)
	var smile := PackedVector2Array()
	for index: int in 9:
		smile.append(head + Vector2((index - 4) * 2.7, 6.0 + 4.0 * (1.0 - pow((index - 4) / 4.0, 2.0))))
	batch.add_polyline(smile, EDGE, 3.4)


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
	batch.add(PackedVector2Array([-half - Vector2(3.0, 3.0), Vector2(half.x + 3.0, -half.y - 3.0), half + Vector2(3.0, 3.0), Vector2(-half.x - 3.0, half.y + 3.0)]), EDGE)
	batch.add(PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)]), MASK)
	batch.add(PackedVector2Array([Vector2(0.0, -19.0), Vector2(13.0, 0.0), Vector2(0.0, 19.0), Vector2(-13.0, 0.0)]), RED)
	batch.transform = Transform2D.IDENTITY
