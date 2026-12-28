class_name WorldTheme
extends Resource
## The look and sound of one world. A new world is a new resource and backdrop scene, without code changes elsewhere.

## What the ground is made of.
enum Ground { EARTH, BRICKS, PLANKS, COMBS, PIXELS }
## What hangs into the picture along the upper edge of the screen.
enum Frame { LEAVES, SPIKES, DRIPS, GEARS, FLAGS }

const AIR_FOLDER: String = "res://assets/audio/ambience/%s.ogg"
## What is heard in the worlds of each kind, when nothing else happens.
const AIRS: Dictionary[DecorPainter.Kind, StringName] = {
	DecorPainter.Kind.FOREST: &"forest", DecorPainter.Kind.SNOW: &"wind", DecorPainter.Kind.MEADOW: &"wind", DecorPainter.Kind.CAVE: &"cave",
	DecorPainter.Kind.EMBER: &"fire", DecorPainter.Kind.CANDY: &"wind", DecorPainter.Kind.CLOCKWORK: &"machines", DecorPainter.Kind.COSMIC: &"void",
	DecorPainter.Kind.DESERT: &"wind", DecorPainter.Kind.REEF: &"deep", DecorPainter.Kind.BLOSSOM: &"forest", DecorPainter.Kind.ROYAL: &"wind",
	DecorPainter.Kind.FAIR: &"wind", DecorPainter.Kind.HARBOR: &"sea", DecorPainter.Kind.NEON: &"machines", DecorPainter.Kind.AUTUMN: &"forest",
	DecorPainter.Kind.JUNGLE: &"rain", DecorPainter.Kind.TOYS: &"night", DecorPainter.Kind.BAMBOO: &"forest", DecorPainter.Kind.HONEY: &"forest",
	DecorPainter.Kind.HAUNTED: &"night", DecorPainter.Kind.PRISM: &"cave", DecorPainter.Kind.SAVANNA: &"night", DecorPainter.Kind.LANTERNS: &"night",
	DecorPainter.Kind.PIXELS: &"void", DecorPainter.Kind.SWAMP: &"night", DecorPainter.Kind.CIRCUS: &"night", DecorPainter.Kind.LIBRARY: &"cave",
	DecorPainter.Kind.STORM: &"rain", DecorPainter.Kind.FALLS: &"sea", DecorPainter.Kind.POND: &"forest",
}
## Ground on which steps sound like sand.
const LOOSE: Array[DecorPainter.Kind] = [DecorPainter.Kind.SNOW, DecorPainter.Kind.DESERT, DecorPainter.Kind.REEF, DecorPainter.Kind.HARBOR, DecorPainter.Kind.CANDY]

@export var id: StringName
@export var title: String
## Scenery behind the level. It fills the screen and has no effect on play.
@export var backdrop: PackedScene
@export var music: MusicTrack

## What grows on the ground.
@export var decor: DecorPainter.Kind
@export var frame: Frame
## Bright worlds get softer shapes in front.
@export var is_bright: bool = false
## Colour of small glowing things.
@export var accent: Color
## Colour of the light that falls into the picture. Transparent for places without any.
@export var light: Color

@export_group("Water")
## Lakes and seas near the surface, and far below it.
@export var water := Color(0.247, 0.624, 0.706)
@export var water_deep := Color(0.039, 0.173, 0.298)
## The sea has corals, bright fish and sharks. Fresh water has weeds, stones, trout and pikes.
@export var is_salty: bool = false

@export_group("Platforms")
@export var ground: Ground
@export var body_top: Color
@export var body_bottom: Color
@export var stone: Color
@export var cover: Color
@export var cover_highlight: Color
@export var roots: Color

@export_group("Hazards")
@export var thorn_base: Color
@export var thorn_tip: Color

@export_group("Pieces")
@export var mushroom: Color

@export_group("Exit")
@export var door_frame: Color
@export var door_frame_edge: Color
@export var door_core: Color
@export var door_rim: Color


## The air of this world as a loop, or of [param weather] when it rains there.
func load_air(is_raining: bool = false) -> AudioStream:
	var air: AudioStreamOggVorbis = load(AIR_FOLDER % (&"rain" if is_raining else AIRS[decor]))
	air.loop = true
	return air


## What steps sound like here: &"soft", &"stone", &"wood" or &"sand".
func get_surface() -> StringName:
	match ground:
		Ground.BRICKS, Ground.COMBS, Ground.PIXELS:
			return &"stone"
		Ground.PLANKS:
			return &"wood"
	return &"sand" if decor in LOOSE else &"soft"
