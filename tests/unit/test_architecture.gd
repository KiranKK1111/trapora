extends GutTest
## Enforces the module dependency table in docs/ARCHITECTURE.md.

const ROOT: String = "res://scripts"
## Each module and the modules it may refer to.
const ALLOWED: Dictionary[String, Array] = {
	"core": [],
	"input": ["core"],
	"android": ["core"],
	"world": ["core", "audio"],
	"audio": ["core"],
	"effects": ["core", "world"],
	"persistence": ["core"],
	"level": ["core"],
	"pieces": ["core", "level"],
	"heroes": ["core", "world"],
	"player": ["core", "input", "world", "heroes"],
	"simulation": ["core", "input", "level", "pieces", "player"],
	"validation": ["core", "input", "level", "pieces", "player", "simulation"],
	"procedural": ["core", "level", "pieces", "player", "validation"],
	"stage": ["core", "level", "pieces", "world"],
	"ui": ["core", "input", "android", "world", "heroes"],
	"gameplay": ["core", "input", "android", "level", "pieces", "player", "simulation", "stage", "world", "audio", "effects"],
	"bootstrap": ["core", "input", "android", "level", "player", "procedural", "persistence", "world", "heroes", "audio", "effects", "ui", "gameplay"],
}

var _module_of_class: Dictionary[String, String] = {}
var _sources: Dictionary[String, String] = {}


func before_all() -> void:
	var class_pattern := RegEx.create_from_string("(?m)^class_name (\\w+)")
	for module: String in DirAccess.get_directories_at(ROOT):
		for path: String in _find_scripts(ROOT.path_join(module)):
			_sources[path] = FileAccess.get_file_as_string(path)
			var found: RegExMatch = class_pattern.search(_sources[path])
			assert_not_null(found, "%s has no class_name" % path)
			if found != null:
				_module_of_class[found.get_string(1)] = module


func _find_scripts(folder: String) -> PackedStringArray:
	var paths: PackedStringArray = []
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension() == "gd":
			paths.append(folder.path_join(file))
	for inner: String in DirAccess.get_directories_at(folder):
		paths.append_array(_find_scripts(folder.path_join(inner)))
	return paths


func test_every_module_is_listed() -> void:
	for module: String in DirAccess.get_directories_at(ROOT):
		assert_has(ALLOWED, module)
	assert_gt(_sources.size(), 90, "scripts were found")


func test_scripts_only_use_allowed_modules() -> void:
	var word := RegEx.create_from_string("\\b[A-Z]\\w+\\b")
	var comment_or_string := RegEx.create_from_string("(?m)\"[^\"\\n]*\"|#.*$")
	for path: String in _sources:
		var module: String = path.trim_prefix(ROOT + "/").get_slice("/", 0)
		for found: RegExMatch in word.search_all(comment_or_string.sub(_sources[path], "", true)):
			var used: String = _module_of_class.get(found.get_string(), module)
			if used != module and not ALLOWED[module].has(used):
				fail_test("%s uses %s from '%s'" % [path, found.get_string(), used])
	pass_test("checked %d scripts" % _sources.size())


func test_dependency_table_has_no_cycles() -> void:
	var resolved: Array[String] = []
	while resolved.size() < ALLOWED.size():
		var before: int = resolved.size()
		for module: String in ALLOWED:
			if not resolved.has(module) and ALLOWED[module].all(func(used: String) -> bool: return resolved.has(used)):
				resolved.append(module)
		if resolved.size() == before:
			fail_test("cycle among modules outside %s" % [resolved])
			return
	pass_test("no cycles")
