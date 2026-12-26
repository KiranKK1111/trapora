class_name BackgroundLevelSource
extends LevelSource
## Lets another source create levels on a worker thread, so the picture never freezes.

## Finished levels that are kept, enough for replaying the current one and starting the next.
const KEPT: int = 3

var _source: LevelSource
var _ready_levels: Dictionary[int, LevelDefinition] = {}
var _task: int = -1
var _task_number: int = 0
var _task_result: LevelDefinition
var _wanted: Array[int] = []


func _init(source: LevelSource) -> void:
	_source = source


func prepare(number: int) -> void:
	_collect(false)
	if _ready_levels.has(number) or _wanted.has(number) or (_task != -1 and _task_number == number):
		return
	_wanted.append(number)
	_start_next()


func is_ready(number: int) -> bool:
	_collect(false)
	if not _ready_levels.has(number):
		prepare(number)
	return _ready_levels.has(number)


func get_level(number: int) -> LevelDefinition:
	prepare(number)
	while not _ready_levels.has(number):
		_collect(true)
	return _ready_levels[number]


## Waits for the running task.
func finish() -> void:
	_wanted.clear()
	_collect(true)


func _collect(wait: bool) -> void:
	if _task != -1 and (wait or WorkerThreadPool.is_task_completed(_task)):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_ready_levels[_task_number] = _task_result
		while _ready_levels.size() > KEPT:
			_ready_levels.erase(_ready_levels.keys()[0])
	_start_next()


func _start_next() -> void:
	if _task == -1 and not _wanted.is_empty():
		_task_number = _wanted.pop_front()
		_task = WorkerThreadPool.add_task(_create.bind(_task_number))


## Runs on the worker thread. Only one task exists at a time, so the source needs no lock.
func _create(number: int) -> void:
	_task_result = _source.get_level(number)
