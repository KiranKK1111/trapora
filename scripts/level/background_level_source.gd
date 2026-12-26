class_name BackgroundLevelSource
extends LevelSource
## Lets another source create levels on a thread of its own, so the picture never freezes. See [ParallelWork] for why it
## does not use the shared pool. Call [method finish] before letting go of it.

## Finished levels that are kept, enough for replaying the current one and starting the next.
const KEPT: int = 3

var _source: LevelSource
var _ready_levels: Dictionary[int, LevelDefinition] = {}
var _thread: Thread
var _task_number: int = 0
var _task_result: LevelDefinition
var _wanted: Array[int] = []


func _init(source: LevelSource) -> void:
	_source = source


func prepare(number: int) -> void:
	_collect(false)
	if _ready_levels.has(number) or _wanted.has(number) or (_thread != null and _task_number == number):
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


## Waits for the running thread.
func finish() -> void:
	_wanted.clear()
	_collect(true)


func _collect(wait: bool) -> void:
	if _thread != null and (wait or not _thread.is_alive()):
		_thread.wait_to_finish()
		_thread = null
		_ready_levels[_task_number] = _task_result
		while _ready_levels.size() > KEPT:
			_ready_levels.erase(_ready_levels.keys()[0])
	_start_next()


func _start_next() -> void:
	if _thread == null and not _wanted.is_empty():
		_task_number = _wanted.pop_front()
		_thread = Thread.new()
		_thread.start(_create.bind(_task_number), Thread.PRIORITY_NORMAL if is_urgent else Thread.PRIORITY_LOW)


## Runs on the thread. Only one exists at a time, so the source needs no lock.
func _create(number: int) -> void:
	_source.is_urgent = is_urgent
	_task_result = _source.get_level(number)
