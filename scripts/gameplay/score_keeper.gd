class_name ScoreKeeper
extends RefCounted
## Decides how many points something is worth. Every piece pays only once per level, however often the player returns.

const GLIMMER: int = 10
const LAP: int = 200
## For coming back from another world.
const ESCAPE: int = 1000
const LEVEL: int = 1000
const NO_DEATHS: int = 1000
const ALL_GLIMMERS: int = 500
const KILL: int = 100
## The prize for a kill stops doubling here.
const MAX_COMBO: int = 6
const FINDS: Dictionary[StringName, int] = {
	&"fruit": 50, &"berry": 50, &"cupcake": 50, &"honey": 50, &"star": 100, &"glimmers": 100, &"surprise": 30, &"bounty": 500, &"big_bounty": 1500, &"pearl": 150,
}
## Share of glimmers in percent for the second star, and deaths allowed for the third.
const STAR_GLIMMERS: int = 70
const STAR_DEATHS: int = 3

## Kills since the player last touched the ground.
var combo: int = 0

var _paid: Dictionary[int, bool] = {}


## Call once per step, before the events of that step are rated.
func update(is_grounded: bool) -> void:
	if is_grounded:
		combo = 0


## The points for the event of a piece, or 0.
func rate(index: int, piece: PieceModel) -> int:
	if _paid.has(index):
		return 0
	var points: int = 0
	if piece.event == &"stomp":
		combo = mini(combo + 1, MAX_COMBO)
		points = KILL << (combo - 1)
	elif piece.event == &"eat" or piece.event == &"gift" or piece.event == &"reveal" or piece.event == &"bounty" or piece.event == &"bounty_small":
		points = FINDS.get(piece.reward, 0)
	if points > 0:
		_paid[index] = true
	return points


## Extra points at the end of a level.
static func get_bonus(stats: AttemptStats) -> int:
	return LEVEL + (NO_DEATHS if stats.deaths == 0 else 0) + (ALL_GLIMMERS if stats.collected.size() == stats.glimmer_total else 0)


static func get_stars(stats: AttemptStats) -> int:
	return 1 + int(stats.collected.size() * 100 >= stats.glimmer_total * STAR_GLIMMERS) + int(stats.deaths <= STAR_DEATHS)
