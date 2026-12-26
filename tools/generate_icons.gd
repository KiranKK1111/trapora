extends SceneTree
## Renders the launcher icons from the SVG sources in assets/icons.

const FOLDER: String = "res://assets/icons"
const LEGACY_SIZE: int = 192
## Android masks adaptive icons. The legacy icon shows about the same middle part.
const LEGACY_CROP := Rect2i(48, 48, 336, 336)


func _initialize() -> void:
	var background: Image = _render("icon_background")
	var foreground: Image = _render("icon_foreground")
	background.save_png(FOLDER + "/adaptive_background.png")
	foreground.save_png(FOLDER + "/adaptive_foreground.png")
	background.blend_rect(foreground, Rect2i(Vector2i.ZERO, foreground.get_size()), Vector2i.ZERO)
	var icon: Image = background.get_region(LEGACY_CROP)
	icon.resize(LEGACY_SIZE, LEGACY_SIZE, Image.INTERPOLATE_LANCZOS)
	icon.save_png(FOLDER + "/icon.png")
	quit()


func _render(file: String) -> Image:
	var image := Image.new()
	image.load_svg_from_string(FileAccess.get_file_as_string("%s/%s.svg" % [FOLDER, file]))
	image.convert(Image.FORMAT_RGBA8)
	return image
