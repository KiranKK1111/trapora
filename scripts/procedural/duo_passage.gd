class_name DuoPassage
extends Passage
## Two tricks that work together: one happens on the ground, the other one all around it.

enum Air { CLOUD, MIST, WIND, DUSK, ECHO }

const TOTAL: int = 5
const NAMES: PackedStringArray = ["cloud", "mist", "wind", "dusk", "echo"]
## Tricks that cannot be passed, or make no sense, together with something in the air. Measured with tools/procedural/try_duos.gd.
const REFUSED: Dictionary[int, Array] = {
	Air.CLOUD: ["HonestDoorPassage", "LaunchPadPassage", "StormCloudPassage", "TimberPassage", "TwoStatuesPassage"],
	Air.MIST: ["DizzyMistPassage", "GlovePongPassage", "InvisibleCeilingPassage", "KindPitPassage", "LandingGonePassage",
			"ShrinkingGroundPassage", "SlipperyIslandsPassage"],
	Air.WIND: ["DizzyMistPassage", "MoodyWindPassage"],
	Air.DUSK: [],
	Air.ECHO: ["EchoWalkPassage", "HonestDoorPassage", "TimberPassage"],
}

var _base: Passage
var _air: Air


func _init(base: Passage, air: Air) -> void:
	super(TRICK, base.first_level, base.weight)
	_base = base
	_air = air


static func is_possible(base: Passage, air: Air) -> bool:
	# Two jokes with the picture at the same time are one too many.
	return not (REFUSED[air] as Array).has(String(base.get_id())) and not (air == Air.DUSK and base is PrankPassage)


func get_id() -> StringName:
	return StringName("%s_%s" % [_base.get_id(), NAMES[_air]])


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	var from: int = to.column
	# Together they are hard enough.
	@warning_ignore("integer_division")
	_base.build(to, random, difficulty / 2)
	var length: int = to.column - from
	match _air:
		Air.CLOUD:
			to.piece(PieceTypes.CLOUD, Rect2i(from, 3, length, Playfield.FLOOR_ROW - 3), Vector2i.ZERO, random.between(15, 20))
		Air.MIST:
			to.piece(PieceTypes.DRAFT, Rect2i(from, 3, length, Playfield.FLOOR_ROW - 3), Vector2i.ZERO, 0, 0, DraftModel.MIRROR)
		Air.WIND:
			to.piece(PieceTypes.DRAFT, Rect2i(from, 3, length, Playfield.FLOOR_ROW - 3), Vector2i(1 if random.chance(50) else -1, 0), random.between(4, 6), 0, DraftModel.WIND)
		Air.DUSK:
			to.piece(PieceTypes.PRANK, Rect2i(from, 2, length, Playfield.FLOOR_ROW - 2), Vector2i.ZERO, 0, 0, PrankModel.DUSK)
		Air.ECHO:
			to.piece(PieceTypes.ECHO, Rect2i(from, 0, length, Playfield.FLOOR_ROW))
	to.ground(3)
