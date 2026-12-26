extends SceneTree
## Models plants, animals and stones in 3D, lights them once, and saves them as the pictures the game shows.
##
## Needs a graphics card. Usage, then import the project:
##   godot --path . --rendering-method forward_plus --script tools/art/bake.gd -- [picture ...]
##
## A tinted picture holds light in red, the second tint in green and glow in blue. Shaders of the game give it the
## colours of a world. The others hold normal colours.

const Models = preload("res://tools/art/land_models.gd")
const Kit = preload("res://tools/art/kit.gd")
const CLAY: Shader = preload("res://tools/art/clay.gdshader")
const MASK: Shader = preload("res://tools/art/mask.gdshader")
const FOLDER: String = "res://assets/art/"
const SHARPNESS: int = 2

@warning_ignore_start("integer_division")


func _initialize() -> void:
	root.size = Vector2i(320, 180)
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	for name: String in Models.PICTURES:
		if wanted.is_empty() or wanted.has(name):
			await _bake(name, Models.PICTURES[name])
	quit()


## Every variant becomes one column of the picture. Several rows are possible, one per model.
func _bake(name: String, plan: Dictionary) -> void:
	var cell: Vector2i = plan.cell
	var count: int = plan.count
	var is_tinted: bool = plan.get("tinted", true)
	var columns: int = plan.get("columns", count)
	var sheet := Image.create_empty(cell.x * columns, cell.y * ceili(float(count) / columns), false, Image.FORMAT_RGBA8)
	for index: int in count:
		var offset: int = plan.get("seed", 0)
		var model: StringName = plan.model
		var kit := Kit.new(1000 + index * 37 + offset)
		var start: int = plan.get("first", 0)
		Models.new().call(model, kit, start + index)
		var node: MeshInstance3D = kit.build()
		if plan.has("fits"):
			_fit(node, plan)
		var picture: Image = await _render(node, plan, is_tinted)
		sheet.blit_rect(picture, Rect2i(Vector2i.ZERO, cell), Vector2i(index % columns, index / columns) * cell)
	var path: String = FOLDER + name + ".png"
	sheet.save_png(ProjectSettings.globalize_path(path))
	print("%s %dx%d" % [path, sheet.get_width(), sheet.get_height()])


## Makes a model smaller that would be cut off at the sides of its cell.
func _fit(node: MeshInstance3D, plan: Dictionary) -> void:
	var cell: Vector2i = plan.cell
	var height: float = plan.height
	var limit: float = height * cell.x / cell.y * 0.485
	var box: AABB = node.get_aabb()
	var half: float = maxf(-box.position.x, box.end.x)
	if half > limit:
		var share: float = limit / half
		node.scale = Vector3(share, 1.0 if plan.fits == "sides" else share, share)


func _render(node: MeshInstance3D, plan: Dictionary, is_tinted: bool) -> Image:
	var cell: Vector2i = plan.cell
	var stage := SubViewport.new()
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.size = cell * SHARPNESS
	stage.msaa_3d = Viewport.MSAA_8X
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	stage.add_child(node)
	var height: float = plan.height
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = height
	camera.near = 0.1
	camera.far = 60.0
	stage.add_child(camera)
	var center: float = plan.get("middle", 0.5)
	var middle := Vector3(0.0, height * center, 0.0)
	var tilt: float = plan.get("tilt", 0.0)
	camera.look_at_from_position(middle + Vector3(0.0, sin(tilt), cos(tilt)) * 30.0, middle)
	_add_lights(stage, plan)
	var clay := ShaderMaterial.new()
	clay.shader = CLAY
	clay.set_shader_parameter(&"is_tinted", is_tinted)
	for setting: String in ["gloss", "roughness", "shine_through"]:
		if plan.has(setting):
			clay.set_shader_parameter(setting, plan[setting])
	node.material_override = clay
	var picture: Image = await _shoot(stage, cell)
	if is_tinted:
		var mask := ShaderMaterial.new()
		mask.shader = MASK
		node.material_override = mask
		var parts: Image = await _shoot(stage, cell)
		_combine(picture, parts)
	stage.queue_free()
	return picture


func _add_lights(stage: SubViewport, plan: Dictionary) -> void:
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color.BLACK
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color(0.86, 0.93, 1.0) if not plan.get("tinted", true) else Color.WHITE
	air.ambient_light_energy = plan.get("ambient", 0.42)
	air.ssao_enabled = true
	var height: float = plan.height
	air.ssao_radius = height * 0.06
	air.ssao_intensity = 2.6
	air.ssao_light_affect = 0.25
	air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var world := WorldEnvironment.new()
	world.environment = air
	stage.add_child(world)
	# The sun from above and the right, a weak light from the left, and an edge of light from behind.
	for light: Array in [[Vector3(-0.55, -0.85, -0.75), 1.25, true], [Vector3(0.9, -0.1, -0.7), 0.22, false], [Vector3(-0.5, -0.35, 0.95), 0.7, false]]:
		var sun := DirectionalLight3D.new()
		sun.look_at_from_position(Vector3.ZERO, light[0] as Vector3)
		sun.light_energy = light[1]
		sun.shadow_enabled = light[2]
		sun.directional_shadow_max_distance = 60.0
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.shadow_blur = 1.6
		stage.add_child(sun)


func _shoot(stage: SubViewport, cell: Vector2i) -> Image:
	for frame: int in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture: Image = stage.get_texture().get_image()
	picture.convert(Image.FORMAT_RGBA8)
	# Edges were mixed with black. Shrink first, then take the black out again.
	picture.resize(cell.x, cell.y, Image.INTERPOLATE_BILINEAR)
	var data: PackedByteArray = picture.get_data()
	for at: int in range(0, data.size(), 4):
		var alpha: int = data[at + 3]
		if alpha > 0 and alpha < 255:
			for channel: int in 3:
				data[at + channel] = mini(data[at + channel] * 255 / alpha, 255)
	return Image.create_from_data(cell.x, cell.y, false, Image.FORMAT_RGBA8, data)


func _combine(picture: Image, parts: Image) -> void:
	var light: PackedByteArray = picture.get_data()
	var mask: PackedByteArray = parts.get_data()
	for at: int in range(0, light.size(), 4):
		light[at] = light[at + 1]
		light[at + 1] = mask[at]
		light[at + 2] = mask[at + 1]
	picture.set_data(picture.get_width(), picture.get_height(), false, Image.FORMAT_RGBA8, light)
