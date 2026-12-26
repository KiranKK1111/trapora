class_name WatcherModel
extends PieceModel
## A stone face that sleeps, wakes and looks. Nobody may move while its eyes are open.

## Parts of a cycle, in percent of its length: asleep, waking, and awake for the rest.
const WAKING: float = 0.52
const AWAKE: float = 0.7
## Forgives the first moment of being looked at.
const GRACE: float = 0.03
const STILL: float = 45.0

var time: float
var has_caught: bool


## The reach is how far it sees to both sides.
func reset() -> void:
	time = spec.period * 0.1 * spec.phase * 0.01
	has_caught = false
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	var before: float = get_share()
	time = fmod(time + delta, spec.period * 0.1)
	has_caught = false
	if before < WAKING and get_share() >= WAKING and absf(player.feet.x - rect.get_center().x) < spec.reach * 1.4:
		event = &"gaze"


func get_share() -> float:
	return time / (spec.period * 0.1)


func is_awake() -> bool:
	return get_share() >= AWAKE


func is_near(x: float, distance: float) -> bool:
	return super(x, distance + spec.reach)


func copy_state(from: PieceModel) -> void:
	time = (from as WatcherModel).time
	has_caught = (from as WatcherModel).has_caught


func overlaps(player: Rect2) -> bool:
	return get_share() >= AWAKE + GRACE and absf(player.get_center().x - rect.get_center().x) < spec.reach


func touch(player: PlayerProbe) -> Contact:
	if absf(player.velocity.x) < STILL:
		return Contact.NONE
	has_caught = true
	event = &"caught"
	return Contact.KILL


func get_state_key() -> int:
	return int(get_share() * 26.0)
