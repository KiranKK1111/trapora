class_name RouteFinder
extends RefCounted
## Searches for inputs that finish a level, by trying moves in the simulation and following the most promising.

const GROUND_STEPS: int = 9
const WAIT_STEPS: int = 12
const AIR_STEPS: int = 8
const MAX_JUMP_STEPS: int = 80
const DEFAULT_EXPANSIONS: int = 1500
## Weakens the player a little, so a level that passes leaves room for human mistakes.
const HANDICAP: float = 0.95
## Pixels of progress a step has to earn. Low values make the search wait at an edge before it walks back.
const STEP_COST: float = 0.25
## Positions closer together than this count as the same.
const GRID: float = 30.0

## One tried position, linked to the one before it.
class Visit:
	extends RefCounted
	var simulation: LevelSimulation
	var parent: Visit
	var leg: Route.Leg
	var steps: int
	var cost: float

var _config: PlayerMotionConfig
var _level: LevelDefinition
var _goal: Vector2
var _heap: Array[Visit] = []
var _seen: Dictionary[int, bool] = {}
## Used simulations, kept to avoid creating thousands of objects.
var _spare: Array[LevelSimulation] = []


func _init(config: PlayerMotionConfig, handicap: float = HANDICAP) -> void:
	_config = config.duplicate()
	_config.run_speed *= handicap
	_config.jump_height *= handicap


func find(level: LevelDefinition, max_expansions: int = DEFAULT_EXPANSIONS) -> Route:
	_level = level
	_goal = Playfield.floor_point(level.exit)
	_heap.clear()
	_seen.clear()
	_spare.clear()
	var route := Route.new()
	var start := Visit.new()
	start.simulation = _create_simulation()
	_push(start)
	while not _heap.is_empty() and route.expansions < max_expansions:
		var node: Visit = _pop()
		var probe: PlayerProbe = node.simulation.probe
		route.farthest_x = maxf(route.farthest_x, probe.feet.x)
		if probe.on_floor and probe.feet.x >= _goal.x and absf(probe.feet.y - _goal.y) < 1.0:
			_finish(route, node)
			break
		route.expansions += 1
		_expand(node)
		_spare.append(node.simulation)
		node.simulation = null
	return route


func _expand(node: Visit) -> void:
	if not node.simulation.probe.on_floor:
		for axis: float in [1.0, 0.0, -1.0]:
			_try(node, axis, 0, AIR_STEPS, AIR_STEPS)
		return
	_try(node, 1.0, 0, GROUND_STEPS, GROUND_STEPS)
	_try(node, 0.0, 0, WAIT_STEPS, WAIT_STEPS)
	_try(node, -1.0, 0, GROUND_STEPS, GROUND_STEPS)
	for hold: int in [3, 11, 30]:
		_try(node, 1.0, hold, MAX_JUMP_STEPS, MAX_JUMP_STEPS)
	for steer: int in [0, 14, 24]:
		_try(node, 1.0, 30, steer, MAX_JUMP_STEPS)
	_try(node, -1.0, 30, 24, MAX_JUMP_STEPS)


func _try(from: Visit, axis: float, hold: int, steer: int, steps: int) -> void:
	var simulation: LevelSimulation = _spare.pop_back() if not _spare.is_empty() else _create_simulation()
	simulation.copy_state(from.simulation)
	var leg := Route.Leg.new()
	leg.axis = axis
	leg.hold = hold
	leg.steer = steer
	for index: int in steps:
		simulation.step(Route.create_intent(leg, index))
		leg.steps = index + 1
		# A jump ends when it lands. A walk that leaves the ground becomes a new decision.
		if simulation.is_dead() or (index > 2 and simulation.probe.on_floor != (hold == 0 and from.simulation.probe.on_floor)):
			break
		if simulation.pieces.contact == PieceModel.Contact.BOUNCE:
			break
	var key: int = _get_key(simulation)
	if simulation.is_dead() or _seen.has(key):
		_spare.append(simulation)
		return
	_seen[key] = true
	var node := Visit.new()
	node.simulation = simulation
	node.parent = from
	node.leg = leg
	node.steps = from.steps + leg.steps
	_push(node)


## Food is ignored: a player who misses it must still be able to finish.
func _create_simulation() -> LevelSimulation:
	var simulation := LevelSimulation.new(_level, _config)
	simulation.food_enabled = false
	return simulation


func _get_key(simulation: LevelSimulation) -> int:
	var probe: PlayerProbe = simulation.probe
	var place: int = int(probe.feet.x / GRID) * 97 + int(probe.feet.y / GRID)
	var pace: int = int(probe.velocity.x / 140.0) * 7 + int(probe.velocity.y / 160.0) + (1000 if probe.on_floor else 0)
	return ((place * 7919 + pace) * 104729 + simulation.pieces.get_state_key(probe.feet.x)) & 0x7FFFFFFFFFFFFFF


func _finish(route: Route, node: Visit) -> void:
	route.is_found = true
	route.steps = node.steps
	while node.parent != null:
		route.legs.append(node.leg)
		node = node.parent
	route.legs.reverse()


# A binary heap, cheapest first.
func _push(node: Visit) -> void:
	node.cost = node.steps * STEP_COST - node.simulation.probe.feet.x
	_heap.append(node)
	var index: int = _heap.size() - 1
	while index > 0:
		var above: int = (index - 1) >> 1
		if _heap[above].cost <= node.cost:
			break
		_heap[index] = _heap[above]
		index = above
	_heap[index] = node


func _pop() -> Visit:
	var top: Visit = _heap[0]
	var last: Visit = _heap.pop_back()
	var size: int = _heap.size()
	if size == 0:
		return top
	var index: int = 0
	while true:
		var child: int = index * 2 + 1
		if child >= size:
			break
		if child + 1 < size and _heap[child + 1].cost < _heap[child].cost:
			child += 1
		if _heap[child].cost >= last.cost:
			break
		_heap[index] = _heap[child]
		index = child
	_heap[index] = last
	return top
