extends SceneTree
## Loads every script, scene and resource, so a compile error or broken reference anywhere fails the check.

const SKIPPED: Array[String] = ["res://addons", "res://.godot", "res://.toolchain", "res://build", "res://android"]

var _checked: int = 0
var _failed: Array[String] = []


func _initialize() -> void:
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
		if file.get_extension() in ["gd", "tscn", "tres"]:
			_check_file(folder.path_join(file))


func _check_file(path: String) -> void:
	_checked += 1
	var resource: Resource = load(path)
	var script := resource as GDScript
	var is_broken: bool = resource == null
	if script != null:
		is_broken = not script.can_instantiate() and not script.is_abstract()
	if is_broken:
		_failed.append(path)
