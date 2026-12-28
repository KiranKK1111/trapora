extends SceneTree
## Sculpts creatures and things out of distance functions, lights them once, and saves the pictures the game shows.
##
## The models are in tools/art/sculpt, the list of pictures in plan.gd next to them. Needs a graphics card. Usage, then import the project:
##   godot --path . --script tools/art/sculpt.gd -- [picture ...] [draft]
##
## Every cell of a picture is one variant or one moment of a movement, and may even be another model. In a tinted picture red is light, green the
## second colour and blue the accent, as in bake.gd. "draft" is faster and rougher.

const Plan = preload("res://tools/art/sculpt/plan.gd")
const FOLDER: String = "res://assets/art/"
const TILE: int = 512

var _smooth: int = 4


func _initialize() -> void:
	root.size = Vector2i(320, 180)
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	if wanted.has("draft"):
		_smooth = 2
		wanted.remove_at(wanted.find("draft"))
	for name: String in Plan.PICTURES:
		if wanted.is_empty() or wanted.has(name):
			await _sculpt(name, Plan.PICTURES[name])
	quit()


func _sculpt(name: String, plan: Dictionary) -> void:
	var cell: Vector2i = plan.cell
	var poses: Array = plan.get("poses", [Vector4.ZERO])
	if plan.has("variants") and not plan.has("poses"):
		poses.resize((plan.variants as Array).size())
		poses.fill(Vector4.ZERO)
	var columns: int = plan.get("columns", poses.size())
	var rows: int = ceili(float(poses.size()) / columns)
	var sheet := Image.create_empty(cell.x * columns, cell.y * rows, false, Image.FORMAT_RGBA8)
	var paint := ShaderMaterial.new()
	var models: Array = plan.get("models", [plan.get("model", "")])
	paint.shader = _create_shader(plan, models[0] as String)
	_set_up(paint, plan)
	paint.set_shader_parameter(&"is_tinted", plan.get("tinted", false))
	paint.set_shader_parameter(&"picture_size", Vector2(cell * _smooth))
	var variants: Array = plan.get("variants", [])
	var changes: Array = plan.get("cells", [])
	for index: int in poses.size():
		if index > 0 and index < models.size() and models[index] != models[index - 1]:
			paint.shader = _create_shader(plan, models[index] as String)
		paint.set_shader_parameter(&"variant", variants[index] if index < variants.size() else index)
		if index < changes.size():
			_set_up(paint, changes[index] as Dictionary)
		paint.set_shader_parameter(&"pose", poses[index])
		var picture: Image = await _render(paint, cell * _smooth)
		var steps: int = _smooth
		while steps > 1:
			picture.shrink_x2()
			@warning_ignore("integer_division")
			steps = steps / 2
		@warning_ignore("integer_division")
		var place := Vector2i(index % columns, index / columns)
		sheet.blit_rect(_separate(picture), Rect2i(Vector2i.ZERO, cell), place * cell)
	sheet.save_png(ProjectSettings.globalize_path(plan.get("target", FOLDER + name + ".png") as String))
	print("%s %dx%d" % [name, sheet.get_width(), sheet.get_height()])


func _set_up(paint: ShaderMaterial, settings: Dictionary) -> void:
	for setting: String in ["tall", "middle", "yaw_pitch", "depth", "sun", "ambient", "step_share", "is_turning", "first_color", "second_color", "accent_color"]:
		if settings.has(setting):
			paint.set_shader_parameter(setting, settings[setting])


func _create_shader(plan: Dictionary, model: String) -> Shader:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\nrender_mode unshaded, blend_disabled;\n#define %s\n" % model
	for part: String in ["base", plan.file, "render"]:
		shader.code += "#include \"res://tools/art/sculpt/%s.gdshaderinc\"\n" % part
	return shader


## In tiles, because the graphics driver gives up on pictures that take too long.
func _render(paint: ShaderMaterial, size: Vector2i) -> Image:
	var whole := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBAH)
	var stage := SubViewport.new()
	stage.disable_3d = true
	stage.transparent_bg = true
	stage.use_hdr_2d = true
	stage.size = Vector2i(TILE, TILE)
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var canvas := ColorRect.new()
	canvas.size = Vector2(TILE, TILE)
	canvas.material = paint
	stage.add_child(canvas)
	root.add_child(stage)
	for y: int in range(0, size.y, TILE):
		for x: int in range(0, size.x, TILE):
			paint.set_shader_parameter(&"tile_from", Vector2(x, y))
			await process_frame
			await RenderingServer.frame_post_draw
			var part: Image = stage.get_texture().get_image()
			part.convert(Image.FORMAT_RGBAH)
			whole.blit_rect(part, Rect2i(0, 0, TILE, TILE), Vector2i(x, y))
	stage.queue_free()
	return whole


## Edges were mixed with nothing. This takes the nothing out of their colour again.
func _separate(picture: Image) -> Image:
	picture.convert(Image.FORMAT_RGBAF)
	var values: PackedFloat32Array = picture.get_data().to_float32_array()
	var bytes := PackedByteArray()
	bytes.resize(values.size())
	for at: int in range(0, values.size(), 4):
		var alpha: float = values[at + 3]
		if alpha > 0.002:
			for channel: int in 3:
				bytes[at + channel] = clampi(roundi(values[at + channel] / alpha * 255.0), 0, 255)
			bytes[at + 3] = clampi(roundi(alpha * 255.0), 0, 255)
	return Image.create_from_data(picture.get_width(), picture.get_height(), false, Image.FORMAT_RGBA8, bytes)
