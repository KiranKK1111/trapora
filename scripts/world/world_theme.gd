class_name WorldTheme
extends Resource
## The look and sound of one world. A new world is a new resource and backdrop scene, without code changes elsewhere.

## What the ground is made of.
enum Ground { EARTH, BRICKS, PLANKS, COMBS, PIXELS }
## What hangs into the picture along the upper edge of the screen.
enum Frame { LEAVES, SPIKES, DRIPS, GEARS, FLAGS }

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
