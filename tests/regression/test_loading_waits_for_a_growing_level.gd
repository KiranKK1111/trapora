extends GutTest
## Levels grew in the thread pool that also loads worlds, and waited there for more threads of the same pool. On devices
## with four cores nothing went on: whoever fell into another world saw a dark picture for ever.

const LIMIT_MS: int = 40000

var _gate := Semaphore.new()


func test_a_level_grows_while_the_shared_pool_is_busy() -> void:
	var tasks: Array[int] = []
	for index: int in OS.get_processor_count() + 2:
		tasks.append(WorkerThreadPool.add_task(_gate.wait, true))
	var source := BackgroundLevelSource.new(LevelGenerator.new(422, LevelFixtures.motion()))
	source.prepare(1)
	var start: int = Time.get_ticks_msec()
	while not source.is_ready(1) and Time.get_ticks_msec() - start < LIMIT_MS:
		OS.delay_msec(20)
	assert_true(source.is_ready(1), "it does not need the pool")
	for task: int in tasks:
		_gate.post()
	for task: int in tasks:
		WorkerThreadPool.wait_for_task_completion(task)
	source.finish()
