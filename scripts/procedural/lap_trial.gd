class_name LapTrial
extends RefCounted
## Plays a lap to find out whether it can be finished. Whoever died in it meets another version, and that one has to be
## possible too. The two parts may run on two threads at the same time.

const PARTS: int = 2

var _lap: LevelDefinition
var _config: PlayerMotionConfig
var _issues: Array[LevelIssue] = []
var _routes: Array[Route] = [null, null]


func _init(lap: LevelDefinition, config: PlayerMotionConfig) -> void:
	_lap = lap
	_config = config
	_issues = LevelStructureValidator.new().check(lap)


func play(part: int) -> void:
	if not _issues.is_empty() or (part == 1 and not _has_other_version()):
		return
	_routes[part] = RouteFinder.new(_config).find(_lap, RouteFinder.DEFAULT_EXPANSIONS, part == 1)


func is_passed() -> bool:
	return _issues.is_empty() and _routes[0].is_found and (_routes[1] == null or _routes[1].is_found)


func add_to(report: GenerationReport) -> void:
	if not _issues.is_empty():
		report.problems.append("structure: %s" % _issues[0])
		return
	for part: int in PARTS:
		var route: Route = _routes[part]
		if route == null:
			continue
		report.expansions += route.expansions
		if not route.is_found:
			report.problems.append("no route past column %d%s" % [int(route.farthest_x / Playfield.CELL), " the second time" if part == 1 else ""])
	if is_passed():
		report.route_seconds += _routes[0].get_seconds()


func _has_other_version() -> bool:
	return _lap.pieces.any(func(piece: PieceSpec) -> bool: return piece.round != PieceSpec.Round.ALWAYS)
