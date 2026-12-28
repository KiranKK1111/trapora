class_name CloudView
extends PieceView
## A small thundercloud with a very bad temper. A kind one turns white and makes a rainbow.

const CALM := Color("8d93a6")
const DARK := Color("464860")
const KIND := Color("fff4ee")
const BOLT := Lightning.LIGHT
const RAINBOW: Array[Color] = [Color("ff7a8a"), Color("ffb45a"), Color("ffe95a"), Color("7fe89a"), Color("7ab8ff"), Color("c08aff")]
var _mood: float = 0.0


func sync(delta: float) -> void:
	var state: CloudModel.State = (model as CloudModel).state
	var is_angry: bool = state == CloudModel.State.WARNING or state == CloudModel.State.STRIKING
	_mood = move_toward(_mood, 1.0 if is_angry else 0.0, delta * 5.0)
	super(delta)


func _draw() -> void:
	var cloud: CloudModel = model
	var middle: Vector2 = model.rect.size * 0.5
	var batch := PolygonBatch.new()
	var is_cheerful: bool = cloud.state == CloudModel.State.CHEERFUL
	if is_cheerful:
		_add_rainbow(batch, middle, minf(cloud.time * 2.5, 1.0))
	elif cloud.state == CloudModel.State.STRIKING:
		_add_bolt(batch, cloud)
	elif cloud.state == CloudModel.State.WARNING:
		_add_warning(batch, cloud)
	elif cloud.state == CloudModel.State.FOLLOWING:
		# Rain falls where it goes.
		for index: int in 6:
			var share: float = fposmod(_time * 1.7 + index * 0.37, 1.0)
			var drop := middle + Vector2((index - 2.5) * 17.0, 30.0 + share * 90.0)
			batch.add_line(drop, drop + Vector2(-2.0, 11.0), Color(0.7, 0.85, 1.0, 0.6 * (1.0 - share)), 2.6)
	batch.draw_on(self)
	var shake: float = sin(_time * 75.0) * 3.0 * _mood
	var color: Color = KIND if is_cheerful else CALM.lerp(DARK, _mood)
	var place := Transform2D(0.0, Vector2(1.0 + 0.02 * sin(_time * 1.7), 1.0), 0.0, middle + Vector2(shake, 4.0 * sin(_time * 2.6)))
	_draw_puffs(place.origin, Vector2(112.0, 56.0), color.darkened(0.45), color.lightened(0.3), 1.3)
	# Lightning lives inside, now here and now there.
	if _mood > 0.0:
		for index: int in 3:
			var flash: float = maxf(sin(_time * (17.0 + index * 5.0) + index * 2.0), 0.0) * _mood
			var at: Vector2 = place * Vector2((index - 1) * 34.0, 6.0 - 12.0 * (index % 2))
			_draw_soft(at, Vector2(44.0, 36.0), Color(BOLT, 0.75 * flash))


## Light on the ground shows where it is about to strike.
func _add_warning(batch: PolygonBatch, cloud: CloudModel) -> void:
	var bolt := Rect2(cloud.get_bolt().position - position, cloud.get_bolt().size)
	var share: float = cloud.time / CloudModel.WARN_TIME
	batch.add(PackedVector2Array([bolt.position, Vector2(bolt.end.x, bolt.position.y), bolt.end, Vector2(bolt.position.x, bolt.end.y)]), Color(BOLT, 0.08 + 0.16 * share))
	batch.add(OrganicShape.ellipse(Vector2(bolt.get_center().x, bolt.end.y), Vector2(20.0 + 26.0 * share, 7.0)), Color(BOLT, 0.35 + 0.45 * share))
	for index: int in 4:
		var at := Vector2(bolt.get_center().x + sin(_time * 40.0 + index * 9.0) * 34.0, bolt.position.y + fposmod(_time * 700.0 + index * 47.0, 120.0))
		batch.add_line(at, at + Vector2(8.0, 9.0), BOLT, 3.0)


func _add_bolt(batch: PolygonBatch, cloud: CloudModel) -> void:
	var bolt := Rect2(cloud.get_bolt().position - position, cloud.get_bolt().size)
	var fade: float = 1.0 - 0.7 * cloud.time / CloudModel.STRIKE_TIME
	Lightning.add(batch, Vector2(bolt.get_center().x, bolt.position.y - 8.0), Vector2(bolt.get_center().x, bolt.end.y), _time, fade)
	batch.add(OrganicShape.ellipse(Vector2(bolt.get_center().x, bolt.end.y), Vector2(46.0, 9.0)), Color(1.0, 1.0, 0.92, 0.8 * fade))


func _add_rainbow(batch: PolygonBatch, middle: Vector2, share: float) -> void:
	for band: int in RAINBOW.size():
		var radius: float = 118.0 - band * 8.0
		var arc := PackedVector2Array()
		for index: int in 19:
			arc.append(middle + Vector2(0.0, 24.0) + Vector2.from_angle(PI + PI * share * index / 18.0) * radius)
		batch.add_polyline(arc, Color(RAINBOW[band], 0.85), 8.6)
