class_name BouncerView
extends PieceView
## A springy mushroom.

const PICTURE: Texture2D = preload("res://assets/art/springcap.png")
## Size of the cap in the picture, as a part of it.
const CAP_WIDTH: float = 0.915
const CAP_HEIGHT: float = 0.88


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material = PlatformSkin.get_paint(theme, &"springcap", _mix_colors)
	add_child(_create_glow(Vector2(model.rect.size.x * 0.5, 14.0), 230.0, theme.mushroom, 0.3))


static func _mix_colors(theme: WorldTheme) -> ShaderMaterial:
	return SpriteBatch.create_paint({
		&"wood": Color("e6d6bc"), &"leaf": theme.mushroom, &"accent": Color("fff6e4"), &"shade": Color(theme.body_bottom, 0.35), &"light": 1.15,
	})


func _draw() -> void:
	var bouncer: BouncerModel = model
	var swing: float = exp(-bouncer.since_bounce * 5.0) * cos(bouncer.since_bounce * 24.0)
	var squash := Vector2(1.0 + swing * 0.22, 1.0 - swing * 0.42) + Vector2(0.012, -0.012) * sin(_time * 2.2)
	var size: Vector2 = model.rect.size
	var shown := Vector2((size.x + 14.0) / CAP_WIDTH, (size.y + 4.0) / CAP_HEIGHT)
	draw_set_transform(Vector2(size.x * 0.5, size.y + 3.0), 0.0, squash)
	# The shader reads the vertex colour as wind, brightness, haze and opacity.
	draw_texture_rect(PICTURE, Rect2(-shown.x * 0.5, -shown.y, shown.x, shown.y), false, Color(0.0, 1.0, 0.0, 1.0))
	draw_set_transform(Vector2.ZERO)
