extends SceneTree
## Loads every script, shader, scene and resource, so a compile error or broken reference anywhere fails the check.

const SKIPPED: Array[String] = ["res://addons", "res://.godot", "res://.toolchain", "res://build", "res://android"]

var _checked: int = 0
var _failed: Array[String] = []
## Which share of the files this process checks: every [member _parts]th, starting with this one.
var _part: int = 0
var _parts: int = 1
var _seen: int = 0


func _initialize() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.size() == 2:
		_part = int(arguments[0])
		_parts = int(arguments[1])
	_check_folder("res://")
	print("Checked %d files, %d failed" % [_checked, _failed.size()])
	for path: String in _failed:
		printerr("FAILED: ", path)
	quit(0 if _failed.is_empty() and _checked > 0 else 1)


func _check_folder(folder: String) -> void:
	for child: String in DirAccess.get_directories_at(folder):
		var path: String = folder.path_join(child)
		if not SKIPPED.has(path):
			_check_folder(path)
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension() in ["gd", "tscn", "tres", "gdshader"]:
			_check_file(folder.path_join(file))


func _check_file(path: String) -> void:
	_seen += 1
	if _seen % _parts != _part:
		return
	_checked += 1
	var resource: Resource = load(path)
	var script := resource as GDScript
	var is_broken: bool = resource == null
	if script != null:
		is_broken = not script.can_instantiate() and not script.is_abstract()
	if resource is Shader:
		# Loading is not enough. Asking for the uniforms compiles it, and prints errors that fail the check.
		(resource as Shader).get_shader_uniform_list()
	if is_broken:
		_failed.append(path)
