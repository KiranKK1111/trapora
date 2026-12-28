extends SceneTree
## Puts the icon for old launchers together. Its two layers come from tools/art/sculpt.gd, pictures icon_front and icon_back.

const FOLDER: String = "res://assets/icons/"
const LEGACY_SIZE: int = 192
## Android masks adaptive icons. The legacy icon shows about the same middle part.
const LEGACY_CROP := Rect2i(66, 66, 300, 300)


func _initialize() -> void:
	var icon: Image = Image.load_from_file(ProjectSettings.globalize_path(FOLDER + "adaptive_background.png"))
	var front: Image = Image.load_from_file(ProjectSettings.globalize_path(FOLDER + "adaptive_foreground.png"))
	icon.blend_rect(front, Rect2i(Vector2i.ZERO, front.get_size()), Vector2i.ZERO)
	icon = icon.get_region(LEGACY_CROP)
	icon.resize(LEGACY_SIZE, LEGACY_SIZE, Image.INTERPOLATE_LANCZOS)
	icon.save_png(ProjectSettings.globalize_path(FOLDER + "icon.png"))
	quit()
