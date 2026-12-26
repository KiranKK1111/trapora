class_name RidgeLayer
extends SceneryLayer
## Hills or mountains along the horizon.

@export var is_mountainous: bool = false
## Sand instead of meadows and woods.
@export var is_sandy: bool = false
@export var top_y: float = 520.0
@export var height: float = 180.0
## Snow or glow on the peaks. Transparent for none.
@export var cap: Color = Color.TRANSPARENT
## Meadows and woods. Without a colour of its own the land has that of the layer.
@export var leaf: Color = Color.TRANSPARENT


func _place_pictures() -> void:
	var meadow: Color = leaf if leaf.a > 0.0 else color
	var rock: Color = color.lightened(0.1) if is_mountainous else meadow.lerp(haze, 0.3).lightened(0.12)
	var snow: Color = Color(cap, 1.0) if cap.a > 0.0 else rock.lightened(0.15)
	var tall: float = (height + 330.0) if is_mountainous else (height + 190.0)
	var batch: SpriteBatch = _add_pictures(&"mountains" if is_mountainous else &"dunes" if is_sandy else &"hills", {&"wood": rock, &"leaf": meadow, &"accent": snow},
			top_y + tall * 0.25)
	batch.material.set(&"shader_parameter/haze_to", top_y + tall)
	# Two copies fill the width, so both ends of the picture meet. The seed moves them and swaps the direction.
	var shift: float = _rng.randf() * WIDTH * 0.5
	var is_mirrored: bool = _flip()
	for copy: int in 3:
		batch.add_rect(0, Rect2(copy * WIDTH * 0.5 - shift, top_y - 30.0, WIDTH * 0.5 + 1.0, tall), is_mirrored)


func _draw_scenery() -> void:
	_draw_base(top_y + height + (290.0 if is_mountainous else 150.0))
