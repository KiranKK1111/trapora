class_name EelView
extends PictureView
## A moray that lives in a crevice between rocks, and shoots out of it. Its body is never stiff: it sways as it hangs
## in the water, a little, so that it stays where the rules say it is.

const PICTURE: int = 3
## The same with open jaws.
const BITING: int = 9
const HEIGHT: float = 172.0
## Where the tip of the nose is in the picture.
const NOSE: float = 0.965
## The body is drawn in this many pieces, each a little to the side of the last.
const SLICES: int = 18
## How far it sways to either side, in pixels, and how long and how quick the waves are that run along it.
const SWAY: float = 9.0
const WAVE: float = 0.034
const WAVE_RATE: float = 3.1


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"beasts", create_swim(&"beasts", 0.02, 5.0))


func get_den() -> Vector2:
	var eel: EelModel = model
	return eel.rect.position + Vector2(eel.rect.size.x * 0.5, eel.rect.size.y if eel.spec.travel.y < 0.0 else 0.0)


func get_nose() -> Vector2:
	var eel: EelModel = model
	return get_den() + Vector2(0.0, signf(eel.spec.travel.y) * eel.length * (1.0 - pull))


func _draw() -> void:
	var eel: EelModel = model
	var out: float = eel.length * (1.0 - pull)
	var up: float = signf(eel.spec.travel.y)
	var den := Vector2(eel.rect.size.x * 0.5, eel.rect.size.y if up < 0.0 else 0.0)
	var rock: Color = _theme.stone.lerp(_theme.water_deep, 0.35).lightened(0.12)
	var turned := Vector2(1.0, -up)
	# The den: a dark crevice between two rocks, with a third in front of it.
	draw_colored_polygon(OrganicShape.ellipse(den + Vector2(0.0, up * 3.0), Vector2(30.0, 10.0), 0.0, 20), _theme.water_deep.darkened(0.8))
	Sculpture.draw(self, &"boulders", 1, Transform2D(0.0, turned, 0.0, den + Vector2(-37.0, -up * 14.0)), 27.0, rock)
	Sculpture.draw(self, &"boulders", 2, Transform2D(0.0, turned, 0.0, den + Vector2(38.0, -up * 11.0)), 24.0, rock.darkened(0.08))
	if out >= 2.0:
		var is_biting: bool = opening > 0.4 if opening >= 0.0 else eel.length > HEIGHT * 0.6
		_draw_body(BITING if is_biting else PICTURE, den, up, out)
	Sculpture.draw(self, &"boulders", 3, Transform2D(0.0, turned, 0.0, den + Vector2(6.0, -up * 2.0)), 13.0, rock.lightened(0.06))


## Only what is out of the den is drawn, from the den to the nose, piece by piece along a line that sways.
func _draw_body(cell: int, den: Vector2, up: float, out: float) -> void:
	var size: Vector2 = _picture.get_size() / Vector2(_grid)
	@warning_ignore("integer_division")
	var origin: Vector2 = Vector2(cell % _grid.x, cell / _grid.x) * size
	var long: float = HEIGHT * size.x / size.y
	var from: float = NOSE - minf(out / long, NOSE - 0.02)
	var lost: float = clampf(_lost_for / LOST_TIME, 0.0, 1.0)
	for index: int in SLICES:
		var start: float = lerpf(from, 1.0, float(index) / SLICES)
		var end: float = lerpf(from, 1.0, float(index + 1) / SLICES)
		var far: float = ((start + end) * 0.5 - from) * long
		# Still at the den, freer towards the head. The slope turns each piece the way the body runs there.
		var reach: float = SWAY * smoothstep(0.0, 110.0, far)
		var wave: float = far * WAVE - _time * WAVE_RATE
		var at: Vector2 = den + Vector2(reach * sin(wave), up * far + SINK * lost * lost)
		draw_set_transform(at, up * PI * 0.5 - up * atan(reach * WAVE * cos(wave)), Vector2(1.0, -up))
		var wide: float = (end - start) * long
		draw_texture_rect_region(_picture, Rect2(-wide * 0.5 - 0.6, -HEIGHT * 0.5, wide + 1.2, HEIGHT),
				Rect2(origin + Vector2(start * size.x, 0.0), Vector2((end - start) * size.x, size.y)), Color(1.0, 1.0, 1.0, 1.0 - lost))
	draw_set_transform(Vector2.ZERO)
