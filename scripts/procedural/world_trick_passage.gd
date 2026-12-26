class_name WorldTrickPassage
extends Passage
## The trick that belongs to one world and is found nowhere else.

const FALL := Vector2i(0, 12)
## In the order in which levels take turns through the worlds.
const NAMES: Array[StringName] = [
	&"lantern_row", &"cake", &"quicksand", &"geyser", &"ice", &"hay_fever",
	&"royal_guard", &"trampoline_cave", &"balloon_flock", &"broadside", &"high_voltage", &"leaf_pile",
	&"cloud_steps", &"swing", &"toy_box", &"meteors", &"silence", &"sticky",
	&"haunted", &"prism", &"stampede", &"assembly_line", &"fireworks", &"glitch",
	&"bog", &"cannonball", &"spilled_ink", &"bad_weather", &"rainbow_bridge", &"weightless",
]

var _world: int


## Worlds count from 0.
func _init(world: int) -> void:
	super(TRICK, 1)
	_world = world


func get_id() -> StringName:
	return NAMES[_world]


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	call(StringName("_build_%s" % NAMES[_world]), to, random)


## Five lanterns, and none of them saves anything.
func _build_lantern_row(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	for index: int in 4:
		to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, FakeDoorModel.LANTERN, 90)
		to.ground(2)
		var is_first: bool = index % 2 == 0
		to.twisted_ground(2, FALL, PieceTrigger.NEAR if is_first else PieceTrigger.NEVER, 20, PieceTrigger.NEVER if is_first else PieceTrigger.NEAR, 20)
		to.ground(2)


## The bakery: moving floors with cakes between them.
func _build_cake(to: LapBuilder, random: SeededRandom) -> void:
	to.ground(3)
	for index: int in 3:
		to.belt(6, -1, random.between(14, 19))
		to.round = PieceSpec.Round.FIRST if index % 2 == 0 else PieceSpec.Round.AGAIN
		to.piece(PieceTypes.CAKE, Rect2i(to.column + 1, to.row - 1, 1, 1), Vector2i.ZERO, 12, 0, &"", 240)
		to.round = PieceSpec.Round.AGAIN if index % 2 == 0 else PieceSpec.Round.FIRST
		to.piece(PieceTypes.CAKE, Rect2i(to.column + 1, to.row - 1, 1, 1), Vector2i.ZERO, 12, 0, CakeModel.PARTY, 240)
		to.round = PieceSpec.Round.ALWAYS
		to.ground(3)
	to.ground(3)


## Quicksand. It takes its time, and the player should not.
func _build_quicksand(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.climb(1)
	to.ground(4)
	for index: int in 3:
		var width: int = random.between(4, 6)
		to.piece(PieceTypes.BUOY, Rect2i(to.column, to.row, width, Playfield.ROWS - to.row), Vector2i(0, 3), 0, 0, BuoyModel.SAND)
		to.glimmer_line(to.column, to.row - 1, width)
		to.gap(width)
		to.ground(2)
		if index == 1:
			to.piece(PieceTypes.CRAWLER, Rect2i(to.column, to.row - 1, 5, 1), Vector2i.ZERO, 26)
			to.ground(6)
	to.ground(3)


## Pits that blow bubbles strong enough to carry a hero.
func _build_geyser(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	for index: int in 2:
		var width: int = random.between(5, 6)
		to.piece(PieceTypes.DRAFT, Rect2i(to.column, 2, width, to.row - 1), Vector2i(0, -1), random.between(18, 20), 0, DraftModel.WIND)
		to.glimmer_line(to.column + 1, to.row - 6, width - 2)
		to.gap(width)
		to.ground(3)
		to.round = PieceSpec.Round.AGAIN if index == 0 else PieceSpec.Round.FIRST
		to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, 1, 1))
		to.round = PieceSpec.Round.ALWAYS
		to.ground(4)


## A frozen pond. Starting is easy, stopping is not.
func _build_ice(to: LapBuilder, random: SeededRandom) -> void:
	to.ground(3)
	for index: int in 3:
		to.belt(random.between(6, 8), 0, 0, BeltModel.ICE)
		if index == 1:
			to.gap(2)
		else:
			to.ground(1)
			to.thorns(to.column, 1)
			to.ground(1)
	to.belt(5, 0, 0, BeltModel.ICE)
	to.ground(4)


## Two creatures with hay fever and two pits.
func _build_hay_fever(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(6)
	for index: int in 2:
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			var hiccups: bool = (index == 0) == (turn == PieceSpec.Round.AGAIN)
			to.piece(PieceTypes.SNEEZER, Rect2i(to.column - 2, to.row - 2, 2, 2), Vector2i(4, 0), 0, 0, SneezerModel.HICCUP if hiccups else &"")
		to.round = PieceSpec.Round.ALWAYS
		to.ground(3)
		var width: int = random.between(7, 8)
		to.glimmer_arc(to.column + 1, width - 2, to.row - 3)
		to.gap(width)
		to.ground(10)


## The royal guard. It is asleep, or on duty, or falling down.
func _build_royal_guard(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(6)
	to.piece(PieceTypes.WATCHER, Rect2i(to.column + 4, to.row - 3, 2, 3), Vector2i.ZERO, 40, 0, &"", 460)
	for index: int in 3:
		var is_first: bool = index % 2 == 0
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			to.piece(PieceTypes.CRUSHER, Rect2i(to.column, to.row - 7, 2, 2), Vector2i(0, 5), 0 if is_first == (turn == PieceSpec.Round.FIRST) else 3, 0, PieceTrigger.NEAR, 30)
		to.round = PieceSpec.Round.ALWAYS
		to.ground(5)
	to.ground(4)


## Mushrooms to jump on, below a ceiling that lets go.
func _build_trampoline_cave(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	to.piece(PieceTypes.BOUNCER, Rect2i(to.column, to.row - 1, 2, 1))
	to.ground(2)
	for index: int in random.between(2, 3):
		to.piece(PieceTypes.DROPPER, Rect2i(to.column + 4, to.row - 10, 1, 1), Vector2i(3, 14))
		to.glimmer_arc(to.column, 4, to.row - 4)
		to.gap(4)
		to.ledge(to.column, to.row, 2)
		to.piece(PieceTypes.BOUNCER, Rect2i(to.column, to.row - 1, 2, 1))
		to.gap(2)
	to.gap(3)
	to.ground(5)


## A whole flock of balloons, and nothing else below.
func _build_balloon_flock(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.climb(1)
	to.ground(4)
	for index: int in 4:
		to.gap(2)
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			var is_hasty: bool = index % 2 == int(turn == PieceSpec.Round.AGAIN)
			to.piece(PieceTypes.BUOY, Rect2i(to.column, to.row + index % 2, 2, 1), Vector2i(0, -2 if is_hasty else -5))
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer(to.column, to.row - 3)
		to.gap(2)
	to.gap(2)
	to.ground(5)


## A broadside: three cannonballs in a row, each a little later than expected.
func _build_broadside(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	var path := Rect2i(to.column, to.row - 1, 26, 1)
	for index: int in 3:
		to.round = PieceSpec.Round.FIRST
		to.piece(PieceTypes.ROLLER, path, Vector2i(-1, 0), 0, 0, &"", 60 + index * 330)
		to.round = PieceSpec.Round.AGAIN
		to.piece(PieceTypes.ROLLER, path, Vector2i(-1, 0), 0, 0, &"", 160 + index * 270)
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_line(to.column + 8, to.row - 3, 10)
	to.ground(29)


## Loose wires. They spark in turn, from the left to the right and back.
func _build_high_voltage(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	for index: int in 6:
		to.piece(PieceTypes.BOLT, Rect2i(to.column + 1, to.row - 6, 1, 6), Vector2i.ZERO, 24, 100 - index * 16)
		to.glimmer(to.column + 1, to.row - 1)
		to.ground(3)
		if index == 2:
			to.belt(5, 1, 14)
	to.ground(3)


## Leaves on the path, with nothing below them, and something that hides in the last pile.
func _build_leaf_pile(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	for index: int in 3:
		var is_first: bool = index != 1
		to.twisted_ground(3, FALL, PieceTrigger.STEP if is_first else PieceTrigger.NEVER, 0, PieceTrigger.NEVER if is_first else PieceTrigger.STEP, 0)
		to.glimmer(to.column - 2, to.row - 1)
		to.ground(3)
	to.ground(5)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, 1, 1))
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.SNEAKY_THORNS, Rect2i(to.column + 2, to.row - 1, 1, 1), Vector2i(-4, 0), 0, 0, PieceTrigger.NEAR, 260)
	to.round = PieceSpec.Round.ALWAYS
	to.ground(5)


## Clouds are not made for walking on. They sink.
func _build_cloud_steps(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.climb(2)
	to.ground(4)
	for index: int in 5:
		to.gap(random.between(1, 2))
		to.piece(PieceTypes.BUOY, Rect2i(to.column, to.row - index % 2, 3, 1), Vector2i(0, 4), 0, 0, BuoyModel.SAND)
		to.glimmer_line(to.column, to.row - 2, 3)
		to.gap(3)
	to.gap(1)
	to.ground(5)


## Logs on vines, one after the other, above pits full of nothing.
func _build_swing(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-1)
	to.ground(4)
	for index: int in 3:
		to.piece(PieceTypes.PENDULUM, Rect2i(to.column + 1, to.row - 7, 1, 1), Vector2i(0, 6), random.between(28, 32), index * 33)
		to.glimmer_arc(to.column, 2, to.row - 1)
		to.gap(2)
		to.ground(4)
		to.piece(PieceTypes.DROPPER, Rect2i(to.column - 2, to.row - 7, 1, 1), Vector2i(1, 6))
	to.ground(3)


## Toy wheels, a toy glove, and a box that is really a toy box.
func _build_toy_box(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	to.piece(PieceTypes.WHEEL, Rect2i(to.column, to.row - 1, 15, 1), Vector2i(-1, 0), 0, 0, WheelModel.HOP, 60)
	to.ground(16)
	to.piece(PieceTypes.JACK, Rect2i(to.column, to.row, 1, 1))
	to.ground(1)
	to.thorns(to.column + 1, 3)
	to.ground(7)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.PUNCHER, Rect2i(to.column, to.row - 2, 1, 2), Vector2i(-2, 0), 0, 0, &"", 80)
	to.round = PieceSpec.Round.ALWAYS
	to.ground(5)


## Rocks fall from the sky, and the path does not last either.
func _build_meteors(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	to.piece(PieceTypes.PIANO, Rect2i(to.column, 0, 22, to.row), Vector2i.ZERO, 8, 5, PianoModel.ROCK)
	for index: int in 3:
		for step: int in 2:
			to.piece(PieceTypes.CRUMBLER, Rect2i(to.column, to.row, 2, 1))
			to.gap(2)
		to.ground(random.between(3, 4))
	to.ground(4)


## A bridge that nobody can see, and somebody who sees everybody.
func _build_silence(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(8)
	to.piece(PieceTypes.WATCHER, Rect2i(to.column - 2, to.row - 3, 2, 3), Vector2i.ZERO, 40, 0, &"", 560)
	to.glimmer_line(to.column, to.row - 1, 8)
	to.piece(PieceTypes.FAITH, Rect2i(to.column, to.row, 8, 1))
	to.gap(8)
	to.ground(4)


## A floor covered with honey. It would like everybody to stay.
func _build_sticky(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	to.belt(8, -1, random.between(22, 25))
	to.ground(2)
	to.piece(PieceTypes.HOPPER, Rect2i(to.column + 1, to.row - 1, 6, 1), Vector2i.ZERO, 12, 40)
	to.belt(9, -1, random.between(18, 21))
	to.piece(PieceTypes.FLYER, Rect2i(to.column - 6, to.row - 4, 9, 1), Vector2i.ZERO, 40, 0)
	to.gap(2)
	to.ground(5)


## Two shy ghosts and a lantern that is not on anybody's side.
func _build_haunted(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	to.piece(PieceTypes.GHOST, Rect2i(to.column, to.row - 5, 22, 5), Vector2i.ZERO, 0, 0)
	to.piece(PieceTypes.GHOST, Rect2i(to.column + 6, to.row - 5, 16, 5), Vector2i.ZERO, 0, 60)
	to.ground(8)
	to.thorns(to.column, 1)
	to.ground(6)
	to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, FakeDoorModel.LANTERN, 90)
	to.ground(2)
	to.twisted_ground(2, FALL, PieceTrigger.NEAR, 20, PieceTrigger.STEP, 0)
	to.ground(6)


## Light that bends everything, even left and right. Twice.
func _build_prism(to: LapBuilder, _random: SeededRandom) -> void:
	to.ground(4)
	for index: int in 2:
		to.piece(PieceTypes.DRAFT, Rect2i(to.column, to.row - 6, 8, 6), Vector2i.ZERO, 0, 0, DraftModel.MIRROR)
		to.ground(3)
		if index == 0:
			to.gap(2)
			to.ground(3)
		else:
			to.thorns(to.column, 1)
			to.ground(5)
		to.glimmer_line(to.column, to.row - 1, 3)
		to.ground(4)


## A stampede. Nobody asks why. Everybody runs.
func _build_stampede(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	var length: int = 28
	to.piece(PieceTypes.ROLLER, Rect2i(to.column, to.row - 1, length, 1), Vector2i(1, 0), 0, 0, &"", 280)
	for index: int in 3:
		to.round = PieceSpec.Round.ALWAYS if index == 0 else (PieceSpec.Round.FIRST if index == 1 else PieceSpec.Round.AGAIN)
		to.piece(PieceTypes.SNEAKY_THORNS, Rect2i(to.column + 12 + index * 5, to.row - 1, 1, 1), Vector2i(-4, 0), 0, 0, PieceTrigger.NEAR, 330)
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_line(to.column + 8, to.row - 3, 12)
	to.ground(length + 3)


## Moving floors in both directions, below stones that do not sleep.
func _build_assembly_line(to: LapBuilder, random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	for index: int in 4:
		var is_first: bool = index % 2 == 0
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			to.piece(PieceTypes.CRUSHER, Rect2i(to.column + 2, to.row - 7, 2, 2), Vector2i(0, 5), 0, 0, PieceTrigger.NEAR if is_first == (turn == PieceSpec.Round.FIRST) else PieceTrigger.NEVER, 30)
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer_line(to.column + 2, to.row - 1, 2)
		to.belt(6, 1 if is_first else -1, random.between(14, 18))
	to.ground(4)


## Fireworks at ground level. Some of them are only pretty.
func _build_fireworks(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	for index: int in 5:
		for turn: int in 2:
			to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
			to.piece(PieceTypes.CAKE, Rect2i(to.column + 1, to.row - 1, 1, 1), Vector2i.ZERO, 8 + (index * 3) % 5, 0, &"" if (index + turn) % 2 == 0 else CakeModel.PARTY, 260)
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer(to.column + 3, to.row - 2)
		to.ground(5)
	to.ground(3)


## An error in the game. The player jumps back and forth between places.
func _build_glitch(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(6)
	var start: int = to.column
	for index: int in 3:
		to.gap(2)
		to.ground(5)
	to.wall(2, 6)
	to.ground(6)
	# The middle one leads on. The next time it is the first one.
	for turn: int in 2:
		to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
		for index: int in 3:
			var door := Rect2i(start + 5 + index * 7, to.row - 2, 1, 2)
			to.piece(PieceTypes.PORTAL, door, Vector2i((start + 25 if index == 1 - turn else start - 4) - door.position.x, 0))
	to.round = PieceSpec.Round.ALWAYS


## A bog that swallows, and frogs that watch.
func _build_bog(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.climb(1)
	to.ground(3)
	for index: int in 2:
		to.piece(PieceTypes.BUOY, Rect2i(to.column, to.row, 6, Playfield.ROWS - to.row), Vector2i(0, 3), 0, 0, BuoyModel.SAND)
		to.gap(6)
		to.piece(PieceTypes.HOPPER, Rect2i(to.column, to.row - 1, 6, 1), Vector2i.ZERO, 12, index * 40)
		to.glimmer_line(to.column + 1, to.row - 3, 3)
		to.ground(7)
	to.ground(2)


## The human cannonball, with a glove for an audience.
func _build_cannonball(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(5)
	to.piece(PieceTypes.LAUNCHER, Rect2i(to.column, to.row - 1, 2, 1))
	to.ground(3)
	to.glimmer_arc(to.column + 1, 8, to.row - 6)
	to.gap(9)
	to.ground(9)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.PUNCHER, Rect2i(to.column, to.row - 2, 1, 2), Vector2i(3, 0), 0, 0, PuncherModel.LATE, 60)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.LAUNCHER, Rect2i(to.column, to.row - 1, 2, 1), Vector2i.ZERO, 0, 0, LauncherModel.HIGH)
	to.round = PieceSpec.Round.ALWAYS
	to.ground(10)


## Spilled ink. In the dark, only the glimmers know where the bridge is.
func _build_spilled_ink(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-2)
	to.ground(3)
	var start: int = to.column
	to.ground(4)
	to.glimmer_line(to.column, to.row - 1, 7)
	to.piece(PieceTypes.FAITH, Rect2i(to.column, to.row, 7, 1))
	to.gap(7)
	to.ground(4)
	to.thorns(to.column, 1)
	to.ground(5)
	to.piece(PieceTypes.PRANK, Rect2i(start, 2, to.column - start, Playfield.FLOOR_ROW - 2), Vector2i.ZERO, 0, 0, PrankModel.DUSK)
	to.ground(3)


## The mountain and the cloud have the same bad day.
func _build_bad_weather(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	to.piece(PieceTypes.CLOUD, Rect2i(to.column, to.row - 8, 20, 8), Vector2i.ZERO, 17)
	for index: int in 3:
		to.piece(PieceTypes.BOLT, Rect2i(to.column + 4, 0, 1, to.row), Vector2i.ZERO, 30, index * 33)
		to.ground(4)
		if index == 1:
			to.gap(2)
		to.ground(3)
	to.ground(3)


## A rainbow that carries, but only those who believe in it.
func _build_rainbow_bridge(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-2)
	to.ground(4)
	for index: int in 2:
		to.glimmer_arc(to.column, 5, to.row - 1)
		to.round = PieceSpec.Round.FIRST
		to.piece(PieceTypes.FAITH, Rect2i(to.column, to.row, 5, 1))
		to.round = PieceSpec.Round.AGAIN
		to.piece(PieceTypes.FAITH, Rect2i(to.column + 2, to.row - 1, 3, 1))
		to.round = PieceSpec.Round.ALWAYS
		to.gap(6)
		to.ground(3)
		to.piece(PieceTypes.DROPPER, Rect2i(to.column - 1, to.row - 7, 1, 1), Vector2i(1, 6))
	to.ground(3)


## Out here, nobody is heavy. Jumps take a very long time.
func _build_weightless(to: LapBuilder, _random: SeededRandom) -> void:
	to.climb(-Playfield.ROWS)
	to.climb(1)
	to.ground(4)
	var start: int = to.column
	to.gap(7)
	to.ground(3)
	to.piece(PieceTypes.FLYER, Rect2i(to.column, to.row - 4, 8, 1), Vector2i.ZERO, 52, 20)
	to.gap(7)
	to.ground(2)
	to.glimmer_line(start + 1, to.row - 5, 5)
	to.glimmer_line(start + 11, to.row - 5, 5)
	to.piece(PieceTypes.DRAFT, Rect2i(start - 1, 1, to.column - start, Playfield.FLOOR_ROW), Vector2i(0, -1), 14, 0, DraftModel.WIND)
	to.ground(4)
