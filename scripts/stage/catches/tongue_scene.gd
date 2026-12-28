class_name TongueScene
extends CatchScene
## Toads and frogs do not bite. A long tongue shoots out, sticks, and comes back with the hero.

const STICK: float = 0.24
const HOME: float = 0.64
const FLESH := Color("c8485c")

## The mouth, from the middle of the body, for one who looks to the right.
var _mouth: Vector2
var _wide: float
var _fit: float
var _way: float
## How far it is above the ground.
var _drop: float


func _init(mouth: Vector2, wide: float, fit: float) -> void:
	_mouth = mouth
	_wide = wide
	_fit = fit


func _begin() -> void:
	length = 1.35
	prey.layer = 1
	_view.raise_to(BACK)
	_way = _get_side()
	var body: PieceModel = _view.model
	var facing: float = (body as HopperModel).facing if body is HopperModel else (body as BossModel).facing
	_view.is_turned = facing != _way
	_drop = maxf(prey.floor_y - body.rect.end.y, 0.0)


## The hero stumbles away, but not far enough.
func _act(_delta: float) -> void:
	_view.lunge = Vector2(0.0, _drop * minf(time * time / 0.02, 1.0))
	var mouth: Vector2 = _get_mouth()
	var stumble: Vector2 = _start + Vector2(_way * 135.0, 0.0) * _part(0.0, 0.18)
	var reel: float = _part(STICK + 0.05, HOME)
	prey.at = stumble.lerp(mouth, reel * reel) - Vector2(0.0, 42.0 * sin(reel * PI))
	prey.turn = _way * (0.25 * _part(0.0, 0.18) - 1.5 * reel)
	prey.stretch = Vector2.ONE * lerpf(1.0, _fit, reel * reel)
	prey.struggle = 1.0
	prey.alpha = 1.0 - _part(HOME - 0.02, HOME + 0.03)
	_view.opening = _part(0.08, 0.14) * (1.0 - _part(HOME, HOME + 0.06))
	_view.growth = 1.0 + 0.22 * _part(HOME, HOME + 0.07) * exp(-maxf(time - HOME, 0.0) * 4.0) * (0.65 + 0.35 * cos((time - HOME) * 24.0))
	_say(&"spit", 0.12)
	_say(&"stomp", STICK)
	_say(&"lost", HOME - 0.1)
	_say(&"sink", HOME)


func _get_mouth() -> Vector2:
	return _view.model.rect.get_center() + _view.lunge + _mouth * Vector2(_way, 1.0)


func _draw() -> void:
	var out: float = _part(0.12, STICK)
	if out <= 0.0 or time > HOME:
		return
	var from: Vector2 = _get_mouth()
	var to: Vector2 = from.lerp(prey.at, out) if time < STICK else prey.at
	var sag := Vector2(0.0, 26.0 * (1.0 - out) + 16.0 * sin(time * 40.0) * (1.0 - _part(STICK, HOME)))
	var line := PackedVector2Array()
	for step: int in 15:
		var share: float = step / 14.0
		line.append(from.lerp((from + to) * 0.5 + sag, share).lerp(((from + to) * 0.5 + sag).lerp(to, share), share))
	var batch := PolygonBatch.new()
	for step: int in 14:
		var wide: float = _wide * (1.0 - 0.45 * sin(step / 14.0 * PI))
		batch.add_line(line[step], line[step + 1], FLESH.darkened(0.35), wide)
		batch.add_line(line[step] - Vector2(0.0, wide * 0.1), line[step + 1] - Vector2(0.0, wide * 0.1), FLESH, wide * 0.7)
		batch.add_line(line[step] - Vector2(0.0, wide * 0.25), line[step + 1] - Vector2(0.0, wide * 0.25), Color(1.0, 0.75, 0.78, 0.75), wide * 0.16)
	batch.draw_on(self)
	_soft(self, to, Vector2.ONE * _wide * 1.7, FLESH)
	_soft(self, to - Vector2(0.0, _wide * 0.4), Vector2.ONE * _wide * 0.7, Color(1.0, 0.8, 0.82, 0.8))
