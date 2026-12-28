class_name CrushScene
extends CatchScene
## Something very heavy. Round things roll on over the hero, everything else simply stays.

const HIT: float = 0.1

var _is_rolling: bool
var _way: float
## How far it rolls on, or falls.
var _distance: float
var _radius: float


func _init(is_rolling: bool) -> void:
	_is_rolling = is_rolling


func _begin() -> void:
	length = 1.0
	prey.layer = 1
	_view.raise_to(BACK)
	_way = _get_side()
	var area: Rect2 = _view.model.rect
	_radius = minf(area.size.x, area.size.y) * 0.5
	if _view is DoomView:
		_radius = DoomView.WHEEL_RADIUS
		_distance = absf(_start.x - (_view as DoomView).get_wheel_center().x) + _radius * 2.4
	elif not _is_rolling:
		# A falling trunk already lies on the hero, everything else still has to come down.
		_distance = maxf(prey.floor_y - 12.0 - area.end.y, 0.0) if not _view is TimberView else 0.0
	else:
		_distance = absf(_start.x - area.get_center().x) + _radius * 2.6


func _act(_delta: float) -> void:
	if _is_rolling:
		var way: float = _distance * minf(time / 0.62, 1.0) * (1.35 - 0.35 * minf(time / 0.62, 1.0))
		_view.lunge = Vector2(_way * way, 3.0 * sin(time * 40.0))
		if not _view is DoomView:
			_view.tilt = _way * way / _radius
	else:
		_view.lunge = Vector2(0.0, _distance * minf(time * time / (HIT * HIT), 1.0))
	var flat: float = _part(0.02, HIT)
	# The weight throws the body to the ground. It lies there, it is not pressed into a new shape.
	prey.turn = _way * PI * 0.5 * flat
	prey.at = Vector2(_start.x + _way * 14.0 * flat, lerpf(_start.y, prey.floor_y - 9.0, flat))
	prey.struggle = 1.0 - flat
	prey.alpha = 1.0 - _part(0.72, length)
	_say(&"giant_step", HIT * 0.5)
	_say(&"lost", HIT)


func _draw() -> void:
	var foot := Vector2(_start.x, prey.floor_y - 4.0)
	_draw_cloud(foot, HIT * 0.5, 22, Vector2(170.0, 30.0), 34.0, Color(_theme.body_top.lightened(0.45), 0.6))
	for index: int in 12:
		var age: float = time - HIT * 0.5
		if age > 0.0:
			var side: float = 1.0 if index % 2 == 0 else -1.0
			var at: Vector2 = foot + Vector2(side * (70.0 + index * 27.0) * age, -(230.0 + index * 31 % 170) * age + 900.0 * age * age)
			if at.y < foot.y + 6.0:
				Sculpture.draw(self, &"stones", index % 4, Transform2D(age * (5.0 + index), at), 9.0 + index % 3 * 4.0, _theme.stone.lightened(0.3))
