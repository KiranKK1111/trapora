class_name SaveStore
extends RefCounted
## Writes [SaveData] to a file so that a crash or an empty battery cannot destroy it.
##
## The new version is written next to the old one and then takes its place. The old one stays as a backup.

const VERSION: int = 1
const DEFAULT_PATH: String = "user://progress.json"

var _path: String
var _task: int = -1


func _init(path: String = DEFAULT_PATH) -> void:
	_path = path


## Returns the newest readable version, or fresh data if there is none.
func read() -> SaveData:
	finish()
	for path: String in [_path, _path + ".bak"]:
		var data: SaveData = _read_file(path)
		if data != null:
			return data
	return SaveData.new()


func write(data: SaveData) -> bool:
	finish()
	return _write_body(JSON.stringify(data.to_dictionary()))


## Saves on a worker thread, for moments in which the player is running. Slow storage would make the picture stop.
func write_soon(data: SaveData) -> void:
	finish()
	_task = WorkerThreadPool.add_task(_write_body.bind(JSON.stringify(data.to_dictionary())))


## Waits until everything is written. Call it before the game ends.
func finish() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _write_body(body: String) -> bool:
	var file: FileAccess = FileAccess.open(_path + ".tmp", FileAccess.WRITE)
	if file == null:
		push_warning("Progress could not be saved: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify({"version": VERSION, "check": body.md5_text(), "body": body}))
	file.close()
	if _read_file(_path + ".tmp") == null:
		push_warning("Progress could not be saved: the file is incomplete")
		return false
	# Only a readable version may replace the backup.
	if _read_file(_path) != null:
		DirAccess.rename_absolute(_path, _path + ".bak")
	return DirAccess.rename_absolute(_path + ".tmp", _path) == OK


func delete() -> void:
	finish()
	for ending: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(_path + ending):
			DirAccess.remove_absolute(_path + ending)


## Returns null if the file is missing, damaged or from a newer version of the game.
func _read_file(path: String) -> SaveData:
	if not FileAccess.file_exists(path):
		return null
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary:
		return null
	var envelope: Dictionary = parser.data
	var version: Variant = envelope.get("version")
	var body: Variant = envelope.get("body")
	if not version is float or int(version as float) != VERSION or not body is String:
		return null
	if envelope.get("check") != (body as String).md5_text() or parser.parse(body as String) != OK or not parser.data is Dictionary:
		return null
	return SaveData.from_dictionary(parser.data as Dictionary)
