class_name SneezerModel
extends PieceModel
## A creature with a cold. Whoever stands in front of its nose is sneezed across the pit.

enum State { CALM, INHALING, SNEEZING, RESTING }

## The first sneeze goes straight up.
const HICCUP := &"hiccup"
const INHALE_TIME: float = 0.85
const SNEEZE_TIME: float = 0.14
const REST_TIME: float = 0.7
const KICK: float = 1150.0
const THROW: float = 1150.0
const HICCUP_THROW: float = 1420.0

var state: State
var time: float
## Finished and running sneezes.
var sneezes: int


func reset() -> void:
	state = State.CALM
	time = 0.0
	sneezes = 0
	rect = Playfield.to_pixels(spec.cells)


## travel.x is the reach of the nose in cells, with its direction.
func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.CALM:
			if player.on_floor and get_breath().has_point(player.feet - Vector2(0.0, 10.0)):
				_enter(State.INHALING)
				event = &"inhale"
		State.INHALING:
			if time >= INHALE_TIME:
				sneezes += 1
				_enter(State.SNEEZING)
				event = &"sneeze"
		State.SNEEZING:
			if time >= SNEEZE_TIME:
				_enter(State.RESTING)
		State.RESTING:
			if time >= REST_TIME:
				_enter(State.CALM)


func copy_state(from: PieceModel) -> void:
	var other: SneezerModel = from
	state = other.state
	time = other.time
	sneezes = other.sneezes


## The blast is over in an instant.
func overlaps(player: Rect2) -> bool:
	return state == State.SNEEZING and time == 0.0 and get_breath().intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.BOUNCE


func get_bounce_speed() -> float:
	return HICCUP_THROW if is_hiccup() else THROW


func get_kick() -> float:
	return 0.0 if is_hiccup() else KICK * signf(spec.travel.x)


func is_hiccup() -> bool:
	return spec.variant == HICCUP and sneezes == 1


func get_state_key() -> int:
	return mini(sneezes, 2) * 1000 + state * 100 + (0 if state == State.CALM else int(time * 8.0))


## The area in front of the nose.
func get_breath() -> Rect2:
	var length: float = absf(spec.travel.x) * Playfield.CELL
	return Rect2(rect.end.x - 30.0 if spec.travel.x > 0 else rect.position.x + 30.0 - length, rect.position.y - 20.0, length, rect.size.y + 20.0)


func _enter(next: State) -> void:
	state = next
	time = 0.0
