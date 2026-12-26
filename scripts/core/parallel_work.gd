class_name ParallelWork
extends RefCounted
## Runs many independent jobs on threads of its own.
##
## Long work must not use Godot's shared pool. It has as many threads as the processor has cores, and loading needs them
## too. On a phone with four cores, jobs that waited for each other there stopped the whole game.

var _job: Callable
var _count: int
var _next: int = 0
var _lock := Mutex.new()


## Calls [param job] once with every number below [param count] and returns when all are done. The calling thread helps.
static func run(job: Callable, count: int, threads: int, priority: Thread.Priority) -> void:
	var work := ParallelWork.new()
	work._job = job
	work._count = count
	var helpers: Array[Thread] = []
	for index: int in mini(threads, count) - 1:
		var helper := Thread.new()
		if helper.start(work._work, priority) == OK:
			helpers.append(helper)
	work._work()
	for helper: Thread in helpers:
		helper.wait_to_finish()


func _work() -> void:
	while true:
		_lock.lock()
		var index: int = _next
		_next += 1
		_lock.unlock()
		if index >= _count:
			return
		_job.call(index)
