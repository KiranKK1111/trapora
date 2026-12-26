class_name PlatformTurf
extends SpriteBatch
## Grass, snow or sand along the upper edge of a block. Grass moves in the wind.

const HEIGHT: float = 96.0
## Where the edge lies in the picture.
const EDGE: float = 34.0
const OVERHANG: float = 5.0
## Worlds without grass.
const SOFT: Array[DecorPainter.Kind] = [
	DecorPainter.Kind.SNOW, DecorPainter.Kind.EMBER, DecorPainter.Kind.CANDY, DecorPainter.Kind.CLOCKWORK, DecorPainter.Kind.COSMIC,
	DecorPainter.Kind.DESERT, DecorPainter.Kind.REEF, DecorPainter.Kind.POND, DecorPainter.Kind.HARBOR, DecorPainter.Kind.NEON, DecorPainter.Kind.TOYS,
	DecorPainter.Kind.HONEY, DecorPainter.Kind.PRISM, DecorPainter.Kind.CIRCUS, DecorPainter.Kind.LIBRARY,
]


func _init(from: float, to: float, theme: WorldTheme) -> void:
	super(&"turf")
	material = PlatformSkin.get_paint(theme, &"turf", _mix_colors)
	var is_soft: bool = theme.decor in SOFT
	add_strip(1 if is_soft else 0, from - OVERHANG, to + OVERHANG, -EDGE, HEIGHT, 0.0 if is_soft else 0.12)


static func _mix_colors(theme: WorldTheme) -> ShaderMaterial:
	return SpriteBatch.create_paint({
		&"wood": theme.cover.lerp(theme.cover_highlight, 0.12), &"leaf": theme.cover.lerp(theme.cover_highlight, 0.38), &"accent": Color("f4fbff") if theme.decor == DecorPainter.Kind.SNOW else theme.cover_highlight,
		&"shade": Color(theme.body_bottom, 0.4), &"light": 1.07,
	})
