class_name ForegroundLayer
extends SceneryLayer
## Dark shapes close to the viewer, along the upper edge of the screen. They frame the picture and move faster than the
## level, which gives it depth. They stay above everything the player has to see.

var theme: WorldTheme


func _init(p_theme: WorldTheme, variation: int) -> void:
	theme = p_theme
	layer_seed = 77 + variation
	color = theme.cover.darkened(0.62) if theme.is_bright else theme.body_bottom.darkened(0.25)
	color.a = 0.93


func _draw_scenery() -> void:
	var x: float = 0.0
	while x < WIDTH:
		match theme.frame:
			WorldTheme.Frame.LEAVES:
				_draw_leaves(x)
			WorldTheme.Frame.DRIPS:
				_draw_drips(x)
			WorldTheme.Frame.GEARS:
				_draw_gears(x)
			WorldTheme.Frame.FLAGS:
				_draw_flags(x)
			WorldTheme.Frame.SPIKES:
				_draw_spikes(x)
		x += _rng.randf_range(380.0, 900.0)


func _draw_leaves(x: float) -> void:
	var root := Vector2(x, -60.0)
	for index: int in 9:
		var angle: float = lerpf(0.12, PI - 0.12, index / 8.0) + _rng.randf_range(-0.12, 0.12)
		var length: float = _rng.randf_range(95.0, 165.0)
		var center: Vector2 = root + Vector2.from_angle(angle) * length * 0.62
		_batch.add(OrganicShape.ellipse(center, Vector2(length * 0.5, length * 0.17), angle, 18), color)
	for index: int in 2:
		var at := Vector2(x + _rng.randf_range(-90.0, 90.0), -40.0)
		var long: float = _rng.randf_range(80.0, 150.0)
		_batch.add_line(at, at + Vector2(0.0, long), color, 4.0)
		for leaf: int in 4:
			var side: float = 1.0 if leaf % 2 == 0 else -1.0
			_batch.add(OrganicShape.ellipse(at + Vector2(side * 9.0, long * (0.4 + leaf * 0.2)), Vector2(11.0, 5.0), side * 0.5, 10), color)


func _draw_drips(x: float) -> void:
	var outline := PackedVector2Array([Vector2(x - 190.0, -80.0), Vector2(x + 190.0, -80.0)])
	for step: int in 25:
		var share: float = step / 24.0
		var edge: float = sin(share * PI)
		outline.append(Vector2(x + 190.0 - 380.0 * share, -78.0 + edge * (76.0 + 40.0 * sin(share * 20.0 + x))))
	_draw_flat(outline, color)


func _draw_gears(x: float) -> void:
	var center := Vector2(x, -36.0)
	var radius: float = _rng.randf_range(70.0, 112.0)
	var turn: float = _rng.randf()
	for tooth: int in 11:
		var way := Vector2.from_angle(turn + TAU * tooth / 11.0)
		var side: Vector2 = way.orthogonal() * radius * 0.17
		_batch.add(PackedVector2Array([center + way * radius * 0.8 + side * 1.35, center + way * radius * 1.2 + side, center + way * radius * 1.2 - side, center + way * radius * 0.8 - side * 1.35]), color)
	_batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius, 0.0, 28), color)


func _draw_spikes(x: float) -> void:
	for index: int in 5:
		var foot := Vector2(x + (index - 2) * 46.0, -40.0)
		var length: float = _rng.randf_range(60.0, 135.0) * (1.0 - absf(index - 2.0) * 0.2)
		_batch.add(PackedVector2Array([foot + Vector2(-26.0, 0.0), foot + Vector2(26.0, 0.0), foot + Vector2(3.0, length), foot + Vector2(-3.0, length)]), color)


## A line with small flags, hanging between two points above the screen.
func _draw_flags(x: float) -> void:
	var last := Vector2(x - 330.0, -46.0)
	var tints: Array[Color] = [theme.accent, theme.mushroom, theme.cover_highlight]
	for step: int in range(1, 12):
		var share: float = step / 11.0
		var next := Vector2(x - 330.0 + 660.0 * share, -46.0 + sin(share * PI) * 74.0)
		_batch.add_line(last, next, color, 4.0)
		var tint: Color = tints[step % 3].lerp(color, 0.35)
		_batch.add(PackedVector2Array([last + Vector2(6.0, 0.0), next - Vector2(6.0, 0.0), (last + next) * 0.5 + Vector2(0.0, 48.0)]), tint)
		last = next
