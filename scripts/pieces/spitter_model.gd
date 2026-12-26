class_name SpitterModel
extends FoeModel
## A plant that spits a seed to the left in a steady rhythm. The seeds fly low enough to jump over.

const SIZE := Vector2(46.0, 62.0)
const SEED_SIZE: float = 24.0
const SEED_SPEED: float = 290.0
const SEED_HEIGHT: float = 26.0

## Seconds since the last seed left.
var since_shot: float


func reset() -> void:
	is_squashed = false
	since_shot = spec.period * 0.1 * spec.phase * 0.01
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(Vector2(area.end.x - SIZE.x - 7.0, area.end.y - SIZE.y), SIZE)


func step(_player: PlayerProbe, delta: float) -> void:
	since_shot += delta
	if not is_squashed and since_shot >= spec.period * 0.1:
		since_shot = 0.0
		event = &"spit"


func copy_state(from: PieceModel) -> void:
	var other: SpitterModel = from
	since_shot = other.since_shot
	is_squashed = other.is_squashed


## The seed dissolves at the left end of the area.
func has_seed() -> bool:
	return not is_squashed and get_seed().position.x > spec.cells.position.x * Playfield.CELL


func get_seed() -> Rect2:
	return Rect2(rect.position.x - SEED_SIZE - since_shot * SEED_SPEED, rect.end.y - SEED_HEIGHT - SEED_SIZE * 0.5, SEED_SIZE, SEED_SIZE)


func overlaps(player: Rect2) -> bool:
	return super(player) or (has_seed() and get_seed().intersects(player))


func is_deadly_to(player: Rect2) -> bool:
	return super(player) or (has_seed() and get_seed().grow(-4.0).intersects(player))


func touch(player: PlayerProbe) -> Contact:
	# Only the plant can be squashed, not its seed.
	if not rect.intersects(player.get_rect()):
		return Contact.KILL if is_deadly_to(player.get_rect()) else Contact.NONE
	return super(player)


func get_state_key() -> int:
	return -1 if is_squashed else int(since_shot * 7.0)
