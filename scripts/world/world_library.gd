class_name WorldLibrary
extends RefCounted
## Hands out the worlds one after the other. Only the world in use and the one after it stay in memory, and the next one
## is loaded in the background while the player is busy with the current level.

var _paths: Array[String]
var _loaded: Dictionary[int, WorldTheme] = {}
var _requested: Dictionary[int, bool] = {}


## [param paths] lists the files of the worlds in the order in which levels take turns through them.
func _init(paths: Array[String]) -> void:
	_paths = paths


func get_count() -> int:
	return _paths.size()


## The world of a level. It becomes the world in use, so the ones before it can be forgotten.
func get_world(number: int) -> WorldTheme:
	var index: int = _get_index(number)
	if not _loaded.has(index):
		_loaded[index] = _finish_loading(index)
	return _loaded[index]


## Starts to load the world of a level without waiting for it.
func prepare(number: int) -> void:
	var index: int = _get_index(number)
	if not _loaded.has(index) and not _requested.has(index):
		if ResourceLoader.load_threaded_request(_paths[index]) == OK:
			_requested[index] = true


## Lets go of every world except those of the given level and the next one.
func keep_only(number: int) -> void:
	var wanted: Array[int] = [_get_index(number), _get_index(number + 1)]
	for index: int in _loaded.keys():
		if index not in wanted:
			_loaded.erase(index)


## Waits for running requests, which must not outlive the game.
func finish() -> void:
	for index: int in _requested.keys():
		_finish_loading(index)


func _finish_loading(index: int) -> WorldTheme:
	if _requested.erase(index):
		return ResourceLoader.load_threaded_get(_paths[index])
	return load(_paths[index])


func _get_index(number: int) -> int:
	return posmod(number - 1, _paths.size())
