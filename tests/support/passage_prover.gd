class_name PassageProver
extends RefCounted
## Proves that building blocks of levels can be finished: at every difficulty, both times, and in a star rush.

const DIFFICULTIES: Array[int] = [0, 50, 100]
const THREADS: int = 3

var _config: PlayerMotionConfig
var _passages: Array[Passage] = []
var _problems: Array[PackedStringArray] = []


func _init(config: PlayerMotionConfig) -> void:
	_config = config


## Returns a line for every problem. An empty result means that everything is possible.
func prove(passages: Array[Passage], threads: int = THREADS) -> PackedStringArray:
	_passages = passages
	_problems.clear()
	for index: int in passages.size() * DIFFICULTIES.size():
		_problems.append(PackedStringArray())
	ParallelWork.run(_prove_one, _problems.size(), threads, Thread.PRIORITY_NORMAL)
	var found := PackedStringArray()
	for lines: PackedStringArray in _problems:
		found.append_array(lines)
	return found


static func create_lap(passage: Passage, difficulty: int) -> LevelDefinition:
	var to := LapBuilder.new()
	to.ground(LevelGenerator.SAFE_START)
	passage.build(to, SeededRandom.new(difficulty + 7), difficulty)
	to.climb(-Playfield.ROWS)
	to.ground(LevelGenerator.SAFE_END)
	var lap: LevelDefinition = to.finish()
	lap.spawn = Vector2i(2, Playfield.FLOOR_ROW - 1)
	lap.exit = Vector2i(lap.columns - 3, Playfield.FLOOR_ROW - 1)
	return lap


## Runs on a thread of its own, and touches nothing but its own lines.
func _prove_one(index: int) -> void:
	@warning_ignore("integer_division")
	var passage: Passage = _passages[index / DIFFICULTIES.size()]
	var difficulty: int = DIFFICULTIES[index % DIFFICULTIES.size()]
	var lap: LevelDefinition = create_lap(passage, difficulty)
	var label: String = "%s at %d" % [passage.get_id(), difficulty]
	var problems: PackedStringArray = []
	for issue: LevelIssue in LevelStructureValidator.new().check(lap):
		problems.append("%s is invalid: %s" % [label, issue.detail])
	for is_again: bool in [false, true]:
		var route: Route = RouteFinder.new(_config).find(lap, RouteFinder.DEFAULT_EXPANSIONS, is_again)
		if not route.is_found:
			problems.append("%s ends at column %d the %s time" % [label, int(route.farthest_x / Playfield.CELL), "second" if is_again else "first"])
	var stopped: String = _rush(lap, difficulty == 50)
	if stopped != "":
		problems.append("%s stops a star rush: %s" % [label, stopped])
	_problems[index] = problems


func _rush(lap: LevelDefinition, is_again: bool) -> String:
	var simulation := LevelSimulation.new(lap, _config)
	simulation.place(simulation.probe.feet, 0, Vector2(-INF, INF) if is_again else Vector2.ZERO)
	simulation.perks.apply(PlayerPerks.STAR)
	for index: int in int(lap.columns * 9.0) + 40:
		if simulation.probe.feet.x >= (lap.exit.x + 0.5) * Playfield.CELL:
			return ""
		if simulation.is_dead():
			break
		simulation.step(PlayerIntent.new(1.0))
	return "%s at column %d" % [simulation.cause, int(simulation.probe.feet.x / Playfield.CELL)]
